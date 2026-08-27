import pandas as pd
import random
from datetime import datetime, timedelta

# Users
users = []
for i in range(1000):
    users.append({
        'user_id': i+1,
        'email': f'user{i+1}@company.com',
        'signup_date': (datetime.now() - timedelta(days=random.randint(1, 730))).date(),
        'plan_type': random.choice(['free', 'pro', 'enterprise']),
        'company_size': random.choice(['small', 'medium', 'large'])
    })
pd.DataFrame(users).to_csv('seeds/users.csv', index=False)

# Events
events = []
for i in range(5000):
    user_id = random.randint(1, 1000)
    events.append({
        'event_id': i+1,
        'user_id': user_id,
        'event_type': random.choice(['login', 'click', 'signup', 'logout']),
        'event_date': (datetime.now() - timedelta(days=random.randint(1, 730))).date(),
        'feature_name': random.choice(['dashboard', 'analytics', 'reports', 'settings'])
    })
pd.DataFrame(events).to_csv('seeds/events.csv', index=False)

# Subscriptions
subscriptions = []
for i in range(1000):
    user_id = i+1
    start_date = (datetime.now() - timedelta(days=random.randint(1, 730))).date()
    end_date = start_date + timedelta(days=random.randint(30, 365))
    subscriptions.append({
        'subscription_id': i+1,
        'user_id': user_id,
        'plan': random.choice(['free', 'pro', 'enterprise']),
        'start_date': start_date,
        'end_date': end_date,
        'status': random.choice(['active', 'cancelled', 'expired'])
    })
pd.DataFrame(subscriptions).to_csv('seeds/subscriptions.csv', index=False)
