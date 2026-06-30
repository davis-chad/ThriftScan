"""
ThriftScan local backend — Flask + GPT-4o Vision
POST /analyze-item  multipart/form-data
  fields: images (repeated JPEG), thrift_price (decimal string)
"""

import base64
import io
import json
import os
import sys

from dotenv import load_dotenv
from flask import Flask, jsonify, request
from openai import OpenAI
from PIL import Image

load_dotenv()

app = Flask(__name__)

OPENAI_API_KEY = os.getenv("OPENAI_API_KEY", "")
if not OPENAI_API_KEY:
    print("ERROR: OPENAI_API_KEY is not set. Copy .env.example to .env and add your key.", file=sys.stderr)
    sys.exit(1)

client = OpenAI(api_key=OPENAI_API_KEY)

# ── Prompt ────────────────────────────────────────────────────────────────────

SYSTEM_PROMPT = """You are an expert clothing reseller with deep knowledge of brands,
secondhand market pricing, and eBay/Poshmark/Depop sell-through rates.

You will receive 2–4 photos of a thrift-store clothing or shoe item and the price
the seller paid. Analyze the item and return ONLY a valid JSON object — no markdown,
no explanation outside the JSON.

Return this exact structure (all fields required):
{
  "brand": "string or null",
  "category": "e.g. Tops / Bottoms / Outerwear / Footwear / Accessories",
  "item_type": "specific item name, e.g. 'Crewneck sweatshirt'",
  "gender": "Men / Women / Unisex / Kids",
  "color": "primary color(s)",
  "material": "fabric composition if visible or inferrable",
  "pattern": "Solid / Striped / Plaid / Graphic / etc.",
  "style_keywords": ["array", "of", "searchable", "style", "terms"],
  "suggested_search_queries": ["2–4 exact eBay/Poshmark search strings to research comps"],
  "condition_checklist": ["specific things the seller should verify before listing"],
  "estimated_resale_low": <number — conservative sold-price based on real comps>,
  "estimated_resale_high": <number — optimistic sold-price>,
  "suggested_list_price": <number — recommended starting ask>,
  "expected_sale_price": <number — realistic final sale price>,
  "estimated_net_profit": <number — expected_sale_price minus thrift_price minus platform fees (~15%) minus shipping (~5)>,
  "recommendation": "Buy" | "Maybe" | "Pass",
  "reasoning": "2–3 sentence explanation of the recommendation and key profit drivers"
}

Recommendation rules:
- "Buy"   → estimated_net_profit > 20 and strong brand/demand
- "Maybe" → estimated_net_profit 8–20 OR uncertain condition/demand
- "Pass"  → estimated_net_profit < 8 OR oversaturated / off-brand item

Be conservative on prices — use actual sold comps, not asking prices.
If the brand is unrecognizable, say null for brand and factor that into pricing."""


def encode_image(file_storage) -> tuple[str, str]:
    """Return (base64_string, media_type) for a Flask FileStorage image."""
    raw = file_storage.read()
    # Normalise to JPEG via Pillow to avoid format surprises
    img = Image.open(io.BytesIO(raw)).convert("RGB")
    buf = io.BytesIO()
    img.save(buf, format="JPEG", quality=85)
    b64 = base64.b64encode(buf.getvalue()).decode("utf-8")
    return b64, "image/jpeg"


def build_user_message(image_files, thrift_price: float) -> list[dict]:
    """Build the multimodal content list for the GPT-4o call."""
    content = []

    for f in image_files:
        b64, mime = encode_image(f)
        content.append({
            "type": "image_url",
            "image_url": {
                "url": f"data:{mime};base64,{b64}",
                "detail": "high",
            },
        })

    content.append({
        "type": "text",
        "text": (
            f"The seller paid ${thrift_price:.2f} for this item at the thrift store. "
            "Analyze the item in the photos and return the JSON object described in your instructions."
        ),
    })

    return content


# ── Route ─────────────────────────────────────────────────────────────────────

@app.route("/analyze-item", methods=["POST"])
def analyze_item():
    # --- parse thrift_price ---
    raw_price = request.form.get("thrift_price", "").strip()
    try:
        thrift_price = float(raw_price)
        if thrift_price < 0:
            raise ValueError
    except (ValueError, TypeError):
        return jsonify({"error": "thrift_price must be a non-negative number"}), 400

    # --- parse images ---
    image_files = request.files.getlist("images")
    if not image_files or len(image_files) < 2:
        return jsonify({"error": "Send between 2 and 4 images in the 'images' field"}), 400
    if len(image_files) > 4:
        image_files = image_files[:4]

    # --- call GPT-4o ---
    try:
        user_content = build_user_message(image_files, thrift_price)

        response = client.chat.completions.create(
            model="gpt-4o",
            response_format={"type": "json_object"},
            messages=[
                {"role": "system", "content": SYSTEM_PROMPT},
                {"role": "user", "content": user_content},
            ],
            max_tokens=1024,
            temperature=0.2,
        )

        raw_json = response.choices[0].message.content
        result = json.loads(raw_json)

    except json.JSONDecodeError as e:
        app.logger.error("GPT-4o returned non-JSON: %s", e)
        return jsonify({"error": "Model returned malformed JSON"}), 502
    except Exception as e:
        app.logger.exception("OpenAI call failed")
        return jsonify({"error": str(e)}), 502

    return jsonify(result), 200


@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "ok"}), 200


# ── Entry point ───────────────────────────────────────────────────────────────

if __name__ == "__main__":
    port = int(os.getenv("PORT", 8080))
    host = os.getenv("HOST", "0.0.0.0")
    print(f"ThriftScan backend running on http://{host}:{port}")
    print("Set Backend URL in the iOS app Settings to: http://localhost:8080")
    app.run(host=host, port=port, debug=True)
