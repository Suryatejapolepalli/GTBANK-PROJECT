import pandas as pd
import random
import os
from faker import Faker
from datetime import datetime

fake = Faker()

os.makedirs("data",exist_ok=True)

# ---------------------------
# Customers
# ---------------------------

customers=[]

for i in range(1,101):

    customers.append({

    "customer_id":f"C{i:04}",
    "customer_name":fake.name(),
    "city":fake.city(),
    "state":fake.state_abbr(),
    "segment":random.choice(
        ["Retail","Premium","Corporate"]
    ),
    "kyc_status":random.choice(
        ["Approved","Pending"]
    )

    })

customers_df=pd.DataFrame(customers)

customers_df.to_csv(
"data/customers.csv",
index=False
)


# ---------------------------
# Accounts
# ---------------------------

accounts=[]

for i in range(1,121):

    cid=f"C{random.randint(1,100):04}"

    accounts.append({

      "account_id":f"A{i:04}",
      "customer_id":cid,
      "account_type":random.choice(
      ["Savings","Checking"]
      ),
      "balance":random.randint(
      1000,
      100000
      )

    })

pd.DataFrame(accounts).to_csv(
"data/accounts.csv",
index=False
)


# ---------------------------
# Cards
# ---------------------------

cards=[]

for i in range(1,81):

    cards.append({

      "card_id":f"CC{i:04}",

      "customer_id":
      f"C{random.randint(1,100):04}",

      "card_type":
      random.choice(
      ["Visa","Master"]
      ),

      "credit_limit":
      random.randint(
      1000,
      30000
      )

    })

pd.DataFrame(cards).to_csv(
"data/cards.csv",
index=False
)


# ---------------------------
# Loans
# ---------------------------

loans=[]

for i in range(1,51):

    loans.append({

      "loan_id":f"L{i:04}",

      "customer_id":
      f"C{random.randint(1,100):04}",

      "loan_amount":
      random.randint(
      5000,
      400000
      ),

      "loan_type":
      random.choice(
      ["Home","Auto","Personal"]
      )

    })

pd.DataFrame(loans).to_csv(
"data/loans.csv",
index=False
)


# ---------------------------
# Transactions
# ---------------------------

tx=[]

for i in range(1,501):

    amt=random.randint(
    100,
    20000
    )

    if i%75==0:
        amt=50000

    tx.append({

      "txn_id":
      f"T{i:06}",

      "account_id":
      f"A{random.randint(1,120):04}",

      "amount":amt,

      "merchant":
      random.choice([
      "Amazon",
      "Target",
      "Walmart",
      "CryptoExchange"
      ]),

      "timestamp":
      datetime.now()

    })

# invalid record

tx.append({

"txn_id":"BAD001",

"account_id":"A9999",

"amount":-500,

"merchant":"Unknown",

"timestamp":datetime.now()

})

pd.DataFrame(tx).to_csv(
"data/transactions.csv",
index=False
)


print("GTBank source data generated")