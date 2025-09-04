import json
import boto3
from datetime import datetime

s3 = boto3.client('s3')
translate = boto3.client('translate')

REQUEST_BUCKET = "capstone-request-bucket-dev-sweet-vervet"
RESPONSE_BUCKET = "capstone-response-bucket-dev-sweet-vervet"

def lambda_handler(event, context):
    for record in event['Records']:
        bucket = record['s3']['bucket']['name']
        key = record['s3']['object']['key']

       
        local_input = f"/tmp/{key}"  
        s3.download_file(bucket, key, local_input)

        # Load JSON
        with open(local_input, 'r', encoding='utf-8') as f:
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

        output_file = f"/tmp/translated-{key}"
        with open(output_file, "w", encoding="utf-8") as f:
            json.dump(output_data, f, indent=2, ensure_ascii=False)

        s3.upload_file(output_file, RESPONSE_BUCKET, f"translated-{key}")

        print(f"✅ Translated {key} -> translated-{key}")
    return {"status": "done"}
