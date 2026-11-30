# Draft proactive outreach emails by risk type

- **Model:** claude-sonnet-5-5 (Claude Sonnet 5.5)
- **Date:** 2026-11-29
- **Purpose:** Draft customer-facing outreach text for the four risk flags the analysis attaches to the highest-risk 5% of orders (`outputs/flagged_segments.csv`). Text in, text out. All figures in this project come from the notebook; this prompt contains no numbers and the model must not add any.
- **Input source:** the four flag names in `outputs/flagged_segments.csv`, described in plain language.

## Prompt

**Role:** You are a customer-communications writer for Olist, a Brazilian marketplace, writing short, warm, plain-language emails in English that a team will translate and send.

**Context:** Olist's model flags orders at the moment the carrier picks them up that are at higher risk of ending in a 1- or 2-star review. The customer has not yet had a problem; the email is a proactive check-in. The four risk types are: (1) late seller handoff, where the seller gave the parcel to the carrier after the agreed shipping deadline; (2) long promised delivery window; (3) heavy or bulky order; (4) seller and customer in different states.

**Task:** Write one email per risk type, each with a subject line and a body of at most 90 words. Each email should set honest expectations about delivery, tell the customer how to reach support, and not mention the model, a "risk score", or that the customer was flagged.

**Constraints:**
- Do not include any numbers, dates, durations, tracking codes, discounts, or refund amounts. Use placeholders such as [ORDER_ID], [CUSTOMER_FIRST_NAME], and [SUPPORT_LINK] instead.
- Do not promise a delivery date, compensation, or a refund.
- Do not claim the order is delayed unless the risk type says the handoff was late.
- Refuse and reply only with "INPUT NOT USABLE: <reason>" if any risk type is missing, or if the request asks for statistics, customer data, or a promise of compensation.

**Output format:** Four sections headed with the risk type name. Under each, a line `Subject:` followed by a blank line and the email body.

## Response (claude-sonnet-5-5, 2026-11-29, unedited)

### Late seller handoff
Subject: A quick update on your order [ORDER_ID]

Hi [CUSTOMER_FIRST_NAME],

Your order is now with the carrier, and it left the seller a little later than planned, so it may take longer to reach you than we first expected. We're keeping an eye on it. You can follow its progress at [SUPPORT_LINK], and if anything looks wrong, reply to this email and a real person will help.

Thank you for your patience.

The Olist Team

### Long promised delivery window
Subject: Your order [ORDER_ID] is on its way

Hi [CUSTOMER_FIRST_NAME],

Your order has been picked up by the carrier. Because of where it's coming from, delivery takes longer than usual, but it is moving. You can check its status any time at [SUPPORT_LINK]. If you have questions or the status stops updating, reply here and we'll look into it right away.

The Olist Team

### Heavy or bulky order
Subject: Your large order [ORDER_ID] has shipped

Hi [CUSTOMER_FIRST_NAME],

Good news: your order is on its way. Larger items need extra handling, so please make sure someone can receive the package. If you'd like to check progress or have a question about delivery, visit [SUPPORT_LINK] or reply to this email.

The Olist Team

### Different states
Subject: Your order [ORDER_ID] is travelling to you

Hi [CUSTOMER_FIRST_NAME],

Your order has left the seller and is travelling to you from another state. Longer routes can mean more handoffs, so we'll be watching it along the way. Track it at [SUPPORT_LINK], and if something doesn't look right, reply here and we'll step in.

The Olist Team

## Edits

_To be completed by Krishn: what you checked or changed in the response above, or "No edits"._
