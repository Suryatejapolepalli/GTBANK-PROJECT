from google.cloud import pubsub_v1
import random
import json
import time
from faker import Faker
from datetime import datetime
fake=Faker()

project_id="globaltrust-banking-platform"
topic_id="gtbank-transaction-stream-topic"

publisher=pubsub_v1.PublisherClient()

topic_path=publisher.topic_path(
project_id,
topic_id
)

while True:

    payload={

  "txn_id":
  f"TXN{random.randint(1000,9999)}",

  "account_id":
  f"A{random.randint(1,120):04}",

  "amount":
  random.randint(100,50000),

  "merchant":
  random.choice([
  "Amazon",
  "Target",
  "CryptoExchange",
  "Walmart"
  ]),

  "location":
  fake.city(),

  "channel":
  random.choice([
  "CARD",
  "ATM",
  "UPI"
  ]),

  "event_time":
  datetime.utcnow().isoformat(),

}

    publisher.publish(
      topic_path,
      json.dumps(payload).encode()
    )

    print(payload)

    time.sleep(3)