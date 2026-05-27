from google.cloud import pubsub_v1
import json
import os

publisher = pubsub_v1.PublisherClient()

project_id="globaltrust-banking-platform"
topic_id="gtbank-file-arrival-topic"

topic_path=publisher.topic_path(
    project_id,
    topic_id
)

def trigger_file_event(event, context):

    payload={

        "bucket":
        event['bucket'],

        "file_name":
        event['name'],

        "event_type":
        "file_arrival"

    }

    publisher.publish(
        topic_path,
        json.dumps(payload).encode("utf-8")
    )

    print(payload)