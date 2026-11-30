# Summarize themes in low-review comments (Portuguese → English)

- **Model:** claude-sonnet-5-5 (Claude Sonnet 5.5)
- **Date:** 2026-11-29
- **Purpose:** Turn raw Portuguese review comments into plain-English themes the sponsor (Marina Alves, VP Customer Experience) can read. Text in, text out. The model is not asked for, and must not produce, any numbers.
- **Input source:** `outputs/low_review_comment_sample.csv` (25 comments drawn with `random_state=42` from `sql/03_low_review_comments.sql`; mojibake repaired in notebook step 6).

## Prompt

**Role:** You are a customer-experience analyst who reads Brazilian Portuguese fluently and writes for a non-technical executive.

**Context:** Olist is a Brazilian marketplace. Below are customer comments attached to 1- and 2-star reviews of delivered orders. The goal is to understand what customers say went wrong so that proactive outreach can address it. The comments are a small sample, not the full set.

**Task:** Group the comments into recurring themes. For each theme give a short English name, one sentence explaining it, and one representative comment quoted in Portuguese with an English translation.

**Constraints:**
- Use only the comments provided. Do not add causes, statistics, or comments that are not in the input.
- Do not state, estimate, or compare any counts, percentages, or rates, including words like "most" or "majority". Describe themes without ranking them.
- Do not give advice about refunds, legal action, or compensation amounts.
- Refuse and reply only with "INPUT NOT USABLE: <reason>" if fewer than 10 comments are provided, if the comments are not in Portuguese, or if they contain personal data such as names, phone numbers, or addresses.

**Output format:** A markdown list of themes, each with the fields `Theme`, `What customers say`, `Example (PT)`, and `Example (EN)`. No introduction or closing remarks.

**Input comments:**
1. Paguei por um produto que estava no anuncio e recebi outro.
2. Ainda não recebi o produto.
3. Ainda não recebi meu produto
4. Não entregou o produto na cor solicitada!
5. Ainda não recebi o produto, já passou do prazo e ninguém entra em contato pra dizer o que houve.
6. Estou com sério problema fiz uma super compra pra vim faltando o meu produto ... e além do mais pagar um frete absurdo para ser entregue pra vim ainda com constrangimento ... quero que resolva logo
7. Muito tempo pra fazer a. entrega de um simples adaptador
8. Péssimo atendimento o produto chegou mais não demorou um pouco
9. Entrei em contato com a empresa 3 vezes e não obtive resposta em nem uma das vezes. Uma falta de respeito com o cliente. O prazo já venceu e meu produto não chegou.
10. comprei três jogos de cama, e só foram entregues dois, tentei entrar em contato porém o atendimento eletrônico não permite,pediu p aguardar uma resposta no e-mail e o mesmo nunca foi respondido
11. Não recomendado o vendedor até agora não recebi o produto
12. COMPREI DOIS SUPORTE E RECEBI APENAS 1.
13. O cartão de memória não funciona. No celular ele aparece como corrompido e no computador ele nem é reconhecido.
14. Aguardando posição sobre o produto
15. Produto Falsificado sem selo
16. O produto pedido foi entregue pela metade. Faltou a trava. Chegou só o porteiro eletrônico.
17. Só foi entregue o alicate pega.... p kit vai ser entregue separadamente?
18. Vocês deveriam passar algum contato direto com o fornecedor, minha encomenda ainda não chegou e agora ?
19. Até hoje não aparece nem o rastreio no site da loja, cadê meu produto?
20. creio que o atraso e dos correios
21. Recebi, porém o tamanho veio menor e ainda tive que ir até os correios retirar pois não entregaram na minha casa, além disso a cor é bem mais escura do que consta no site.
22. Preciso que faça estorno. O produto veio cheiro de queimado e não funciona
23. são muito mal para atener os seus clientes, não entregam a mercadoria no prazo.
24. Já paguei e o produto não foi entregue. Ainda espero receber o produto mesmo com atraso pois já está pago
25. Sempre comprei no site e fique muito satisfeito infelizmente pela primeira vez aconteceu esse imprevisto. Espero que o problema seja resolvido em breve pois preciso da mercadoria

## Response (claude-sonnet-5-5, 2026-11-29, unedited)

- **Theme:** Order not delivered / past the promised date
  **What customers say:** The product has not arrived, the deadline has passed, and tracking shows nothing.
  **Example (PT):** "Ainda não recebi o produto, já passou do prazo e ninguém entra em contato pra dizer o que houve."
  **Example (EN):** "I still haven't received the product, the deadline has passed, and nobody contacts me to say what happened."

- **Theme:** Incomplete orders
  **What customers say:** Only part of a multi-item purchase arrived, with no explanation of whether the rest is coming.
  **Example (PT):** "COMPREI DOIS SUPORTE E RECEBI APENAS 1."
  **Example (EN):** "I BOUGHT TWO HOLDERS AND RECEIVED ONLY 1."

- **Theme:** Unanswered contact attempts
  **What customers say:** Customers tried to reach the seller or Olist, got automated replies or silence, and feel ignored.
  **Example (PT):** "Entrei em contato com a empresa 3 vezes e não obtive resposta em nem uma das vezes."
  **Example (EN):** "I contacted the company 3 times and did not get a reply any of the times."

- **Theme:** Wrong or not-as-described item
  **What customers say:** The product differs from the listing in type, colour, or size, or is suspected to be counterfeit.
  **Example (PT):** "Paguei por um produto que estava no anuncio e recebi outro."
  **Example (EN):** "I paid for a product that was in the listing and received a different one."

- **Theme:** Defective product
  **What customers say:** The item arrives but does not work or is damaged, and the customer asks for a refund.
  **Example (PT):** "O cartão de memória não funciona. No celular ele aparece como corrompido e no computador ele nem é reconhecido."
  **Example (EN):** "The memory card does not work. On the phone it shows as corrupted and the computer doesn't recognise it at all."

- **Theme:** Pickup and last-mile friction
  **What customers say:** Delivery required the customer to collect the parcel at a post office, or customers blame the postal service for delay.
  **Example (PT):** "creio que o atraso e dos correios"
  **Example (EN):** "I believe the delay is the post office's."

## Edits

_To be completed by Krishn: what you checked or changed in the response above (for example, translations verified against the source comments), or "No edits"._
