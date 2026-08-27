import pandas as pd
import random
from datetime import datetime, timedelta

# --- 1. Users with Realistic Tier Skew ---
print("Generating users...")
plan_weights = ['free'] * 70 + ['pro'] * 20 + ['enterprise'] * 10

users = []
for i in range(1, 1001):
    signup_dt = datetime.now() - timedelta(
        days=random.randint(30, 730),
        hours=random.randint(0, 23),
        minutes=random.randint(0, 59)
    )
    users.append({
        'user_id': i,
        'email': f'user{i}@company.com',
        'signup_timestamp': signup_dt,
        'plan_type': random.choice(plan_weights),
        'company_size': random.choice(['small', 'medium', 'large'])
    })
df_users = pd.DataFrame(users)

# --- 2. Events Guaranteed After Signup ---
print("Generating events...")
events = []
event_id = 1

for u in users:
    # 20-120 events per user (realistic SaaS engagement)
    num_events = random.randint(20, 120)
    signup_dt = u['signup_timestamp']
    max_days = (datetime.now() - signup_dt).days

    # Some users are "power users" (more events)
    if random.random() < 0.2:  # 20% power users
        num_events = random.randint(100, 300)

    for _ in range(num_events):
        # Event timestamp = signup + random offset
        event_dt = signup_dt + timedelta(
            days=random.randint(0, max_days),
            hours=random.randint(0, 23),
            minutes=random.randint(0, 59)
        )
        events.append({
            'event_id': event_id,
            'user_id': u['user_id'],
            'event_type': random.choice(['login', 'click', 'report_export', 'logout', 'feature_use']),
            'event_timestamp': event_dt,
            'feature_name': random.choice(['dashboard', 'analytics', 'reports', 'settings', 'api'])
        })
        event_id += 1

df_events = pd.DataFrame(events)

# --- 3. Subscriptions with Overlaps and Gaps ---
print("Generating subscriptions...")
subscriptions = []

for i, u in enumerate(users, 1):
    user_id = u['user_id']
    signup_dt = u['signup_timestamp']

    # Some users have multiple subscription periods
    num_subscriptions = random.choices([1, 2, 3], weights=[0.7, 0.2, 0.1])[0]

    current_start = signup_dt
    for j in range(num_subscriptions):
        start_date = current_start
        duration = random.randint(30, 365)  # 1-12 months
        end_date = start_date + timedelta(days=duration)
        status = 'active'

        if end_date > datetime.now():
            end_date = None
            status = 'active'
        else:
            status = random.choice(['cancelled', 'expired'])

        subscriptions.append({
            'subscription_id': len(subscriptions) + 1,
            'user_id': user_id,
            'plan': random.choice(['free', 'pro', 'enterprise']),
            'start_date': start_date,
            'end_date': end_date,
            'status': status
        })

        # Next subscription starts after a gap (if any)
        gap = random.randint(0, 30)
        current_start = end_date + timedelta(days=gap) if end_date else None
        if not current_start or current_start > datetime.now():
            break

df_subscriptions = pd.DataFrame(subscriptions)

# --- 4. Save to seeds/ ---
print("Saving to seeds/...")
df_users.to_csv('seeds/users.csv', index=False)
df_events.to_csv('seeds/events.csv', index=False)
df_subscriptions.to_csv('seeds/subscriptions.csv', index=False)

print("Done!")
print(f"Users: {len(df_users)}")
print(f"Events: {len(df_events)}")
print(f"Subscriptions: {len(df_subscriptions)}")