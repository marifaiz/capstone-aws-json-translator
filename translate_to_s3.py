import json
import boto3
import sys
from datetime import datetime

translate = boto3.client('translate')
s3 = boto3.client('s3')

# Buckets from Terraform outputs
REQUEST_BUCKET = "capstone-request-bucket-dev-sweet-vervet"
RESPONSE_BUCKET = "capstone-response-bucket-dev-sweet-vervet"

def translate_file(input_file):
    with open(input_file, 'r', encoding='utf-8') as f:
        data = json.load(f)

    source_lang = data["source_language"]
    target_lang = data["target_language"]
    texts = data["texts"]

    translations = []
    for text in texts:
        response = translate.translate_text(
            Text=text,
            SourceLanguageCode=source_lang,
            TargetLanguageCode=target_lang
        )
        translations.append(response["TranslatedText"])

    output_data = {
        "source_language": source_lang,
        "target_language": target_lang,
        "original_texts": texts,
        "translated_texts": translations,
        "timestamp": datetime.utcnow().isoformat()
    }

    output_file = "translated_output.json"
    with open(output_file, "w", encoding="utf-8") as f:
        json.dump(output_data, f, indent=2, ensure_ascii=False)

    print(f"✅ Translation saved locally as {output_file}")

    s3.upload_file(output_file, RESPONSE_BUCKET, output_file)
    print(f"✅ Uploaded {output_file} to {RESPONSE_BUCKET}")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python translate_to_s3.py <input_json_file>")
    else:
        translate_file(sys.argv[1])
