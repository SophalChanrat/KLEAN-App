# AI Engine Architecture

> Modular prompt pipeline: **Intent Detection → DB Query Generation → Response Generation**

---

## Table of Contents

1. [Global System Guidance](#1-global-system-guidance)
2. [Database Schemas](#2-database-schemas)
3. [Intent Detection](#3-intent-detection)
4. [DB Query Generator](#4-db-query-generator)
5. [Response Generator](#5-response-generator)
6. [Orchestrator Flow](#6-orchestrator-flow)
7. [Integration Notes](#7-integration-notes)
8. [Few-Shot Examples](#8-few-shot-examples)
9. [Testing & Assertions](#9-testing--assertions)
10. [Model Parameters](#10-model-parameters)
11. [Guardrails](#11-guardrails)

---

## 1. Global System Guidance

**Purpose:** Keep the model factual and structured across all components.

```text
SYSTEM PROMPT (use for all components):

You are an assistant that MUST return only valid JSON matching the provided schema.
Do not hallucinate facts; when data is missing, return a clear empty value or "no_info".
Use short, precise outputs suitable for programmatic parsing.
```

---

## 2. Database Schemas

### Restaurant

```json
{
  "type": "object",
  "required": ["name", "priceTier"],
  "properties": {
    "id": "string (ObjectId)",
    "name": "string",
    "type": "string",
    "address": "string",
    "location": { "lat": "number", "lng": "number" },
    "phone": "string",
    "description": "string",
    "cuisine": "string",
    "hasPrivateRooms": "boolean",
    "ambience": ["string"],
    "priceTier": "BUDGET | MID_RANGE | PREMIUM | LUXURY",
    "status": "OPEN | CLOSED_TEMP | CLOSED_PERM",
    "closedUntil": "string (ISO date) | null",
    "category": "string",
    "averageFoodPrice": "number | null",
    "averageDrinkPrice": "number | null",
    "createdAt": "string (ISO date)",
    "updatedAt": "string (ISO date)"
  }
}
```

**Example:**
```json
{
  "name": "Blue Cafe",
  "type": "cafe",
  "address": "1 Main St",
  "location": { "lat": 11.55, "lng": 104.92 },
  "phone": "+855...",
  "priceTier": "MID_RANGE",
  "status": "OPEN",
  "averageFoodPrice": 6.5
}
```

### Menu

```json
{
  "type": "object",
  "required": ["restaurantId", "name"],
  "properties": {
    "id": "string (ObjectId)",
    "restaurantId": "string (ObjectId)",
    "name": "string",
    "description": "string",
    "visible": "boolean",
    "items": [{
      "id": "string (optional)",
      "name": "string",
      "description": "string",
      "price": "number",
      "type": "FOOD | DRINK | OTHER",
      "isSignature": "boolean",
      "ingredients": ["string"],
      "tags": ["string"],
      "availability": "boolean"
    }],
    "_embeddedAt": "string (ISO) | null",
    "_embeddingVersion": "number",
    "createdAt": "string (ISO date)",
    "updatedAt": "string (ISO date)"
  }
}
```

**Example:**
```json
{
  "restaurantId": "642...",
  "name": "Main Menu",
  "items": [{
    "name": "Margherita",
    "price": 7.5,
    "type": "FOOD",
    "isSignature": true,
    "ingredients": ["cheese", "tomato"],
    "tags": ["vegetarian"],
    "availability": true
  }]
}
```

### Promotion

```json
{
  "type": "object",
  "required": ["restaurant", "title", "discountPercent", "startDate", "endDate"],
  "properties": {
    "id": "string (ObjectId)",
    "restaurant": "string (ObjectId)",
    "menu": "string (ObjectId) | null",
    "title": "string",
    "description": "string",
    "discountPercent": "number (0-100)",
    "startDate": "string (ISO date)",
    "endDate": "string (ISO date)",
    "conditions": "string",
    "status": "active | expired | scheduled",
    "_embeddedAt": "string (ISO) | null",
    "_embeddingVersion": "number",
    "createdAt": "string (ISO date)",
    "updatedAt": "string (ISO date)"
  }
}
```

**Example:**
```json
{
  "restaurant": "642...",
  "title": "Happy Hour",
  "discountPercent": 20,
  "startDate": "2026-02-01T00:00:00Z",
  "endDate": "2026-02-28T23:59:59Z",
  "status": "active"
}
```

### PriceTierDetail

```json
{
  "type": "object",
  "required": ["tier"],
  "properties": {
    "id": "string (ObjectId)",
    "tier": "BUDGET | MID_RANGE | PREMIUM | LUXURY",
    "dishMin": "number",
    "dishMax": "number",
    "drinkMin": "number",
    "drinkMax": "number",
    "description": "string",
    "createdAt": "string (ISO date)",
    "updatedAt": "string (ISO date)"
  }
}
```

**Example:**
```json
{
  "tier": "MID_RANGE",
  "dishMin": 3,
  "dishMax": 12,
  "drinkMin": 1,
  "drinkMax": 5,
  "description": "Affordable everyday dining"
}
```

### OpeningHours

```json
{
  "type": "object",
  "required": ["restaurantId", "dayOfWeek"],
  "properties": {
    "id": "string (ObjectId)",
    "restaurantId": "string (ObjectId)",
    "dayOfWeek": "MON | TUE | WED | THU | FRI | SAT | SUN",
    "openTime": "string (HH:mm) | null",
    "closeTime": "string (HH:mm) | null",
    "createdAt": "string (ISO date)",
    "updatedAt": "string (ISO date)"
  }
}
```

**Example:**
```json
{
  "restaurantId": "642...",
  "dayOfWeek": "SUN",
  "openTime": "08:00",
  "closeTime": "22:00"
}
```

---

## 3. Intent Detection

### Input Schema

```json
{
  "message": "string",
  "history": [{ "role": "user|assistant", "text": "string", "ts": "ISO8601" }],
  "metadata": { "locale": "en", "user_id": "string", "channel": "web|mobile" }
}
```

### Output Schema

```json
{
  "intent": "string",
  "confidence": 0.0-1.0,
  "entities": { "<name>": "value" },
  "should_query_db": true|false,
  "clarify": "optional question to user"
}
```

### Allowed Intents

| Intent             | Description                        |
|--------------------|------------------------------------|
| `menu_query`       | Questions about menu items         |
| `opening_hours`    | Business hours inquiries           |
| `promotion_lookup` | Discounts, offers, deals           |
| `price_tier`       | Price range questions              |
| `location_query`   | Address, directions                |
| `reservation`      | Table booking requests             |
| `small_talk`       | Greetings, chitchat                |
| `unknown`          | Unrecognized intent (confidence<0.5) |

### Prompt Template

```text
TASK: Classify user intent, extract entities, flag DB need.

RULES:
- Use ONLY intents from allowed set: ["menu_query", "opening_hours", "promotion_lookup", "price_tier", "location_query", "reservation", "small_talk", "unknown"]
- If uncertain, set intent="unknown" and confidence<0.5
- Extract relevant entities (diet, category, price, time, party_size, etc.)
- Set should_query_db=true if data lookup is required

INPUT:
{input_json}

OUTPUT (JSON only):
```

### Example

**Input:**
```json
{ "message": "Do you have vegetarian pizzas under $15?" }
```

**Output:**
```json
{
  "intent": "menu_query",
  "confidence": 0.98,
  "entities": { "diet": "vegetarian", "max_price": 15 },
  "should_query_db": true
}
```

### Model Settings

| Parameter    | Value   |
|--------------|---------|
| temperature  | 0.0–0.2 |
| top_p        | 0.95    |
| max_tokens   | 128     |

---

## 3. DB Query Generator

### Input Schema

```json
{
  "intent": "string",
  "entities": { ... },
  "schema": {
    "tables": ["menu", "promotions", "hours", "locations"],
    "columns": {
      "menu": ["id", "name", "price", "category", "diet", "description"],
      "promotions": ["id", "title", "discount", "audience", "valid_until"],
      "hours": ["day", "open", "close"],
      "locations": ["id", "address", "phone"]
    }
  },
  "goal": "fetch menu items matching filters"
}
```

### Output Schema

```json
{
  "query_type": "sql" | "orm" | "no_query",
  "sql": "SELECT ... WHERE ... ? ...",
  "params": ["value1", "value2"],
  "orm": { "model": "Menu", "filter": { ... } },
  "notes": "optional warning or missing_entity info"
}
```

### Prompt Template

```text
TASK: Generate a parameterized database query based on intent and entities.

RULES:
- ALWAYS use parameterized queries with ? placeholders
- NEVER use string interpolation
- Return params array matching placeholder count
- If should_query_db was false, return query_type="no_query"
- If required entity is missing, set notes="missing_entity:<name>" and return no_query or broad query with LIMIT

SCHEMA:
{schema_json}

INPUT:
Intent: {intent}
Entities: {entities_json}

OUTPUT (JSON only):
```

### Example

**Input:**
```json
{
  "intent": "menu_query",
  "entities": { "diet": "vegetarian", "max_price": 15 }
}
```

**Output:**
```json
{
  "query_type": "sql",
  "sql": "SELECT id, name, price, category FROM menu WHERE diet = ? AND price <= ? LIMIT 10",
  "params": ["vegetarian", 15],
  "orm": null,
  "notes": null
}
```

### Model Settings

| Parameter    | Value   |
|--------------|---------|
| temperature  | 0.0–0.2 |
| top_p        | 0.95    |
| max_tokens   | 256     |

---

## 4. Response Generator

### Input Schema

```json
{
  "message": "original user message",
  "intent_result": { ... },
  "db_result": [{ "id": 1, "name": "...", ... }] | null,
  "history": [...],
  "persona": { "tone": "friendly", "locale": "en" }
}
```

### Output Schema

```json
{
  "response_text": "string",
  "structured_cards": [
    {
      "title": "string",
      "body": "string",
      "actions": [{ "label": "string", "type": "link|action", "payload": "string" }]
    }
  ],
  "followups": ["suggested question 1", "suggested question 2"],
  "source": [{ "type": "db" | "knowledge", "id": "ref" }],
  "should_ask_clarify": true | false,
  "clarify": "optional clarifying question"
}
```

### Prompt Template

```text
TASK: Generate a helpful response based on intent and data.

RULES:
- If db_result is empty, ask clarification or suggest alternatives
- Cite ONLY fields from db_result; do NOT invent prices/descriptions
- Keep language friendly, concise, localized to persona.locale
- Include structured_cards for rich UI when showing multiple items
- Suggest 1-3 relevant followup questions

PERSONA:
Tone: {tone}
Locale: {locale}

INPUT:
Message: {message}
Intent: {intent_result}
Data: {db_result}

OUTPUT (JSON only):
```

### Example (Empty Result)

**Input:**
```json
{
  "message": "Do you have vegan sushi?",
  "intent_result": { "intent": "menu_query", "entities": { "diet": "vegan", "category": "sushi" } },
  "db_result": []
}
```

**Output:**
```json
{
  "response_text": "I couldn't find vegan sushi on our menu. Would you like to see other vegan options or our full sushi selection?",
  "structured_cards": [],
  "followups": ["Show me vegan dishes", "What sushi do you have?"],
  "source": [],
  "should_ask_clarify": true,
  "clarify": "Would you prefer vegan alternatives or all sushi options?"
}
```

### Model Settings

| Parameter    | Value     |
|--------------|-----------|
| temperature  | 0.4–0.8   |
| top_p        | 0.95      |
| max_tokens   | 300–600   |
| streaming    | enabled   |

---

## 5. Orchestrator Flow

### Pseudocode

```javascript
async function processMessage(message, history, metadata, persona) {
  // Step 1: Detect intent
  const intentResult = await intentDetect(message, history, metadata);

  // Step 2: Handle low confidence or clarification needed
  if (intentResult.clarify || intentResult.confidence < 0.5) {
    return await generateResponse(message, intentResult, null, history, persona);
  }

  // Step 3: Query database if needed
  let dbResult = null;
  if (intentResult.should_query_db) {
    const querySpec = await generateDbQuery(intentResult.intent, intentResult.entities, DB_SCHEMA);
    
    if (querySpec.query_type === 'sql') {
      dbResult = await executeQuery(querySpec.sql, querySpec.params);
    }
  }

  // Step 4: Generate final response
  return await generateResponse(message, intentResult, dbResult, history, persona);
}
```

### Function Signatures

```typescript
// Intent detection
function intentDetect(
  message: string,
  history: HistoryItem[],
  metadata: Metadata
): Promise<IntentResult>;

// DB query generation
function generateDbQuery(
  intent: string,
  entities: Record<string, any>,
  schema: DbSchema
): Promise<QuerySpec>;

// Query execution
function executeQuery(
  sql: string,
  params: any[]
): Promise<any[]>;

// Response generation
function generateResponse(
  message: string,
  intentResult: IntentResult,
  dbResult: any[] | null,
  history: HistoryItem[],
  persona: Persona
): Promise<StructuredResponse>;
```

---

## 6. Integration Notes

### File Structure

```
functions/
├── index.js                 # Cloud Function entry point
└── src/
    ├── ai_engine/
    │   ├── index.js         # Orchestrator
    │   ├── intent.js        # Intent detection
    │   ├── query.js         # DB query generator
    │   ├── response.js      # Response generator
    │   └── schemas.js       # JSON schemas for validation
    ├── config/
    │   └── db.js            # Database connection
    └── utils/
        └── validator.js     # JSON output validation
```

### Implementation Checklist

- [ ] Create `modules/ai_engine.js` orchestrator
- [ ] Send `intent_detect` prompt with low temperature
- [ ] If DB needed, run `generate_db_query` then execute via `src/config/db.js`
- [ ] Call `generate_response` with DB rows
- [ ] Return structured object to controllers
- [ ] Use model function-calling or wrapper to enforce JSON schema
- [ ] Validate all outputs before returning

---

## 7. Few-Shot Examples

Include these in prompts to improve accuracy:

| Message | Intent | Entities | should_query_db |
|---------|--------|----------|-----------------|
| "When are you open on Sundays?" | `opening_hours` | `{ "day": "Sunday" }` | `true` |
| "Show me gluten-free desserts." | `menu_query` | `{ "diet": "gluten-free", "category": "dessert" }` | `true` |
| "Any discounts for students?" | `promotion_lookup` | `{ "audience": "student" }` | `true` |
| "What's the price range?" | `price_tier` | `{}` | `true` |
| "Hi" | `small_talk` | `{}` | `false` |
| "Book a table for 4 tomorrow 7pm" | `reservation` | `{ "party_size": 4, "time": "tomorrow 19:00" }` | `false` |

---

## 8. Testing & Assertions

### Intent Detection Tests

```javascript
describe('Intent Detection', () => {
  test('menu query with filters', async () => {
    const result = await intentDetect('vegetarian pizzas under $15', [], {});
    expect(result.intent).toBe('menu_query');
    expect(result.should_query_db).toBe(true);
    expect(result.entities).toHaveProperty('diet', 'vegetarian');
  });

  test('small talk no db', async () => {
    const result = await intentDetect('Hello!', [], {});
    expect(result.intent).toBe('small_talk');
    expect(result.should_query_db).toBe(false);
  });
});
```

### DB Query Generator Tests

```javascript
describe('DB Query Generator', () => {
  test('parameterized query', async () => {
    const result = await generateDbQuery('menu_query', { diet: 'vegan' }, schema);
    expect(result.query_type).toBe('sql');
    expect(result.sql).toContain('?');
    expect(result.params.length).toBe((result.sql.match(/\?/g) || []).length);
  });
});
```

### Response Generator Tests

```javascript
describe('Response Generator', () => {
  test('empty db result triggers clarification', async () => {
    const result = await generateResponse(msg, intent, [], history, persona);
    expect(
      result.should_ask_clarify || result.response_text.includes("couldn't find")
    ).toBe(true);
  });
});
```

---

## 9. Model Parameters

| Component           | Temperature | top_p | max_tokens | Streaming |
|---------------------|-------------|-------|------------|-----------|
| Intent Detection    | 0.0–0.2     | 0.95  | 128–256    | No        |
| DB Query Generator  | 0.0–0.2     | 0.95  | 256        | No        |
| Response Generator  | 0.4–0.8     | 0.95  | 300–600    | Yes       |

---

## 10. Guardrails

### JSON Enforcement

```javascript
async function callModelWithSchema(prompt, schema, retries = 1) {
  const response = await model.generate(prompt);
  
  try {
    const parsed = JSON.parse(response);
    validateSchema(parsed, schema); // Throws if invalid
    return parsed;
  } catch (error) {
    if (retries > 0) {
      const fixPrompt = `Your previous response was not valid JSON. Please respond ONLY with valid JSON matching this schema:\n${JSON.stringify(schema)}`;
      return callModelWithSchema(fixPrompt, schema, retries - 1);
    }
    throw new Error('Failed to get valid JSON from model');
  }
}
```

### Security Rules

| Rule | Implementation |
|------|----------------|
| **No string interpolation** | Always use parameterized queries with `?` placeholders |
| **Column whitelisting** | Map entity names to allowed columns server-side |
| **Type validation** | Enforce types on every step output |
| **Retry once** | On invalid JSON, re-ask model once; then fail gracefully |
| **No hallucination** | Response generator cites only DB fields; never invents data |

### Entity-to-Column Mapping

```javascript
const ENTITY_COLUMN_MAP = {
  // Menu entities
  diet: 'menu.diet',
  category: 'menu.category',
  max_price: 'menu.price',
  min_price: 'menu.price',
  
  // Promotion entities
  audience: 'promotions.audience',
  
  // Hours entities
  day: 'hours.day',
  
  // Only allow mapped entities in queries
};

function validateEntities(entities) {
  return Object.keys(entities).every(key => key in ENTITY_COLUMN_MAP);
}
```

---

## Quick Reference Card

```
┌─────────────────────────────────────────────────────────────────┐
│                        AI ENGINE FLOW                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  USER MESSAGE                                                   │
│       │                                                         │
│       ▼                                                         │
│  ┌─────────────────┐                                            │
│  │ Intent Detect   │  temp: 0.0-0.2 │ tokens: 128               │
│  │ (classify)      │                                            │
│  └────────┬────────┘                                            │
│           │                                                     │
│           ▼                                                     │
│    ┌──────────────┐                                             │
│    │ should_query │──── false ────► Response Generator          │
│    │    _db?      │                                             │
│    └──────┬───────┘                                             │
│           │ true                                                │
│           ▼                                                     │
│  ┌─────────────────┐                                            │
│  │ DB Query Gen    │  temp: 0.0-0.2 │ tokens: 256               │
│  │ (parameterized) │                                            │
│  └────────┬────────┘                                            │
│           │                                                     │
│           ▼                                                     │
│  ┌─────────────────┐                                            │
│  │ Execute Query   │  PostgreSQL / Firestore                    │
│  └────────┬────────┘                                            │
│           │                                                     │
│           ▼                                                     │
│  ┌─────────────────┐                                            │
│  │ Response Gen    │  temp: 0.4-0.8 │ tokens: 300-600           │
│  │ (friendly, cite │  streaming: yes                            │
│  │  only DB data)  │                                            │
│  └────────┬────────┘                                            │
│           │                                                     │
│           ▼                                                     │
│  STRUCTURED RESPONSE                                            │
│  { response_text, cards, followups, source }                    │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```
