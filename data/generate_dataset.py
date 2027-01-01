!pip install -q faker pandas numpy

import pandas as pd
import numpy as np
from faker import Faker
from datetime import datetime, timedelta

fake = Faker()
np.random.seed(42)

n_rows = 50000
categories = [
    'Billing & Refund', 'Account Access', 'Technical Bug',
    'Order Delay', 'Policy Inquiry', 'Onboarding Help'
]
# 3 categories drive the majority of volume & SLA breaches (Pareto)
cat_probs = [0.28, 0.24, 0.20, 0.12, 0.09, 0.07]

priorities = ['CRITICAL', 'HIGH', 'MEDIUM', 'LOW']
sla_map = {'CRITICAL': 4, 'HIGH': 8, 'MEDIUM': 24, 'LOW': 48}
channels = ['chat', 'email', 'web_form']
regions = ['US-East', 'US-West', 'Canada']

start_date = datetime(2026, 1, 1)
created_times = [
    start_date + timedelta(
        days=int(np.random.randint(0, 180)),
        hours=int(np.random.choice(range(24), p=[
            0.02, 0.02, 0.02, 0.02, 0.02, 0.03,
            0.03, 0.04, 0.04, 0.04, 0.04, 0.04,
            0.04, 0.04, 0.05, 0.05, 0.06, 0.07,
            0.09, 0.09, 0.06, 0.05, 0.02, 0.02
        ])),
        minutes=int(np.random.randint(0, 60))
    )
    for _ in range(n_rows)
]

df = pd.DataFrame({
    'ticket_id': [f'TKT-{100000 + i}' for i in range(n_rows)],
    'created_at': created_times,
    'channel': np.random.choice(channels, n_rows, p=[0.45, 0.40, 0.15]),
    'issue_category': np.random.choice(categories, n_rows, p=cat_probs),
    'priority': np.random.choice(priorities, n_rows, p=[0.10, 0.25, 0.45, 0.20]),
    'agent_id': [f'AG-{np.random.randint(101, 141)}' for _ in range(n_rows)],
    'region': np.random.choice(regions, n_rows, p=[0.45, 0.35, 0.20]),
    'qa_audit_score': np.clip(np.random.normal(86, 8, n_rows), 50, 100).round(1)
})

# First response time (minutes) - higher during 18:00-22:00 UTC peak
is_peak = df['created_at'].dt.hour.between(18, 22)
base_frt = np.random.exponential(scale=18, size=n_rows)
df['frt_minutes'] = np.where(is_peak, base_frt * 2.1, base_frt).round(1)
df['first_response_at'] = df['created_at'] + pd.to_timedelta(df['frt_minutes'], unit='m')

# Resolution time (hours) with higher breach probability on top 3 categories & peak hours
sla_target = df['priority'].map(sla_map)
is_top3 = df['issue_category'].isin(['Billing & Refund', 'Account Access', 'Technical Bug'])
multiplier = np.where(is_top3 & is_peak, 1.35, np.where(is_top3, 0.95, 0.55))
res_hours = np.clip(sla_target * multiplier * np.random.lognormal(0, 0.45, n_rows), 0.5, 96).round(2)
df['resolved_at'] = df['created_at'] + pd.to_timedelta(res_hours, unit='h')

# Save lightweight sample for GitHub (1,000 rows) + full file for Colab/Power BI
df.head(1000).to_csv('raw_tickets_sample.csv', index=False)
df.to_csv('raw_tickets_50k.csv', index=False)
print("Done! Sample saved: raw_tickets_sample.csv | Full dataset: raw_tickets_50k.csv")
print("Total rows:", len(df))
