# Card Authorizer - API Testing with cURL

## Overview

This guide provides cURL commands for testing the Card Authorizer API without using Postman. All API endpoints can be
tested directly from the command line using these standardized cURL commands.

## Environment Setup

Set the base URL for your environment:

```bash
# Local development
BASE_URL="http://localhost:8080"

# Docker Compose
BASE_URL="http://localhost:8080"

# Docker Swarm (replace NODE_IP with your node IP)
NODE_IP="192.168.1.100"
BASE_URL="http://$NODE_IP:8080"

# Kubernetes (via port-forward)
BASE_URL="http://localhost:8080"
```

## Health Check

### Test Application Status

```bash
curl "$BASE_URL/actuator/health"
```

Expected response:

```json
{
  "status": "UP"
}
```

## Successful Card Operations

### 1. Successful Purchase - Visa

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "number": "4532015112830366",
    "expiration": "12/2027",
    "cvv": "123",
    "email": "john.doe@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 100.00
  }'
```

### 2. Successful Purchase - Mastercard

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Jane Smith",
    "number": "5425233430109903",
    "expiration": "11/2027",
    "cvv": "654",
    "email": "jane.smith@example.com",
    "brand": "Mastercard",
    "type": "PURCHASE",
    "value": 250.00
  }'
```

### 3. Successful Purchase - American Express

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Maria Garcia",
    "number": "378282246310005",
    "expiration": "05/2027",
    "cvv": "1234",
    "email": "maria.garcia@example.com",
    "brand": "American Express",
    "type": "PURCHASE",
    "value": 500.00
  }'
```

### 4. Large Purchase - Near Limit

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "number": "4532015112830366",
    "expiration": "12/2027",
    "cvv": "123",
    "email": "john.doe@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 4500.00
  }'
```

## Error Scenarios

### 1. Invalid CVV

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "number": "4532015112830366",
    "expiration": "12/2027",
    "cvv": "999",
    "email": "john.doe@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 100.00
  }'
```

### 2. Invalid Expiration Date

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "number": "4532015112830366",
    "expiration": "12/2026",
    "cvv": "123",
    "email": "john.doe@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 100.00
  }'
```

### 3. Invalid Cardholder Name

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Wrong Name",
    "number": "4532015112830366",
    "expiration": "12/2027",
    "cvv": "123",
    "email": "john.doe@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 100.00
  }'
```

### 4. Invalid Email

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "number": "4532015112830366",
    "expiration": "12/2027",
    "cvv": "123",
    "email": "wrong.email@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 100.00
  }'
```

### 5. Insufficient Balance

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "number": "4532015112830366",
    "expiration": "12/2027",
    "cvv": "123",
    "email": "john.doe@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 15000.00
  }'
```

### 6. Card Not Found

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Unknown User",
    "number": "4111111111111111",
    "expiration": "12/2027",
    "cvv": "123",
    "email": "unknown@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 100.00
  }'
```

### 7. Invalid Card Number (Luhn Failed)

```bash
curl -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "number": "4532015112830367",
    "expiration": "12/2027",
    "cvv": "123",
    "email": "john.doe@example.com",
    "brand": "Visa",
    "type": "PURCHASE",
    "value": 100.00
  }'
```

## Card Queries

### 1. Get Card - Visa

```bash
curl "$BASE_URL/api/v1/card/4532015112830366"
```

### 2. Get Card - Mastercard

```bash
curl "$BASE_URL/api/v1/card/5425233430109903"
```

### 3. Get Card - American Express

```bash
curl "$BASE_URL/api/v1/card/378282246310005"
```

### 4. Get Card - Discover

```bash
curl "$BASE_URL/api/v1/card/6011111111111117"
```

### 5. Get Card - Not Found (404)

```bash
curl "$BASE_URL/api/v1/card/9999999999999999"
```

## All Available Test Cards

### Card 1 - Visa (John Doe)

```bash
curl "$BASE_URL/api/v1/card/4532015112830366"
```

Balance: 5000.00 | CVV: 123 | Expiration: 12/2027

### Card 2 - Visa (Jane Smith)

```bash
curl "$BASE_URL/api/v1/card/4556737586899855"
```

Balance: 7500.00 | CVV: 456 | Expiration: 06/2026

### Card 3 - Visa (Robert Johnson)

```bash
curl "$BASE_URL/api/v1/card/4916338506082832"
```

Balance: 1000.00 | CVV: 789 | Expiration: 09/2028

### Card 5 - Mastercard (Jane Smith)

```bash
curl "$BASE_URL/api/v1/card/5425233430109903"
```

Balance: 3000.00 | CVV: 654 | Expiration: 11/2027

### Card 8 - Amex (Maria Garcia)

```bash
curl "$BASE_URL/api/v1/card/378282246310005"
```

Balance: 20000.00 | CVV: 1234 | Expiration: 05/2027

### Card 10 - Discover (Michael Brown)

```bash
curl "$BASE_URL/api/v1/card/6011111111111117"
```

Balance: 4500.00 | CVV: 222 | Expiration: 10/2027

## Automated Testing Script

Create a test script to run all API tests:

```bash
#!/bin/bash

# test_api.sh
BASE_URL="http://localhost:8080"

echo "Testing Card Authorizer API..."
echo "================================"

# Test Health Check
echo -e "\n1. Health Check:"
curl -s "$BASE_URL/actuator/health" | jq '.status'

# Test Successful Operations
echo -e "\n2. Testing Successful Operations:"
curl -s -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{"name":"John Doe","number":"4532015112830366","expiration":"12/2027","cvv":"123","email":"john.doe@example.com","brand":"Visa","type":"PURCHASE","value":100.00}' \
  | jq '.message'

# Test Error Scenario
echo -e "\n3. Testing Error Scenario (Invalid CVV):"
curl -s -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{"name":"John Doe","number":"4532015112830366","expiration":"12/2027","cvv":"999","email":"john.doe@example.com","brand":"Visa","type":"PURCHASE","value":100.00}' \
  | jq '.message'

# Test Card Query
echo -e "\n4. Testing Card Query:"
curl -s "$BASE_URL/api/v1/card/4532015112830366" | jq '.number'

echo -e "\nAll tests completed!"
```

Make it executable:

```bash
chmod +x test_api.sh
./test_api.sh
```

## Response Validation

### Successful Response

```json
{
  "id": 6,
  "message": "SUCCESS"
}
```

### Error Response

```json
{
  "id": null,
  "message": "ERROR"
}
```

## Load Testing

Generate multiple requests for load testing:

```bash
# Generate 10 purchase requests
for i in {1..10}; do
  curl -X POST "$BASE_URL/api/v1/operation" \
    -H "Content-Type: application/json" \
    -d "{\"name\":\"John Doe\",\"number\":\"4532015112830366\",\"expiration\":\"12/2027\",\"cvv\":\"123\",\"email\":\"john.doe@example.com\",\"brand\":\"Visa\",\"type\":\"PURCHASE\",\"value\":$((RANDOM % 1000 + 100)).00}" \
    -s -o /dev/null -w "Request $i: %{http_code}\n"
  sleep 0.5
done
```

## Troubleshooting

### Connection Issues

```bash
# Test if service is reachable
curl -I "$BASE_URL/actuator/health"

# Check response time
time curl -s "$BASE_URL/actuator/health" > /dev/null
```

### JSON Parsing Issues

```bash
# Pretty print JSON responses
curl -s "$BASE_URL/api/v1/card/4532015112830366" | python -m json.tool

# Or using jq (install: sudo apt-get install jq)
curl -s "$BASE_URL/api/v1/card/4532015112830366" | jq .
```

### Verbose Output

```bash
# See detailed request/response
curl -v -X POST "$BASE_URL/api/v1/operation" \
  -H "Content-Type: application/json" \
  -d '{"name":"John Doe","number":"4532015112830366","expiration":"12/2027","cvv":"123","email":"john.doe@example.com","brand":"Visa","type":"PURCHASE","value":100.00}'
```

## Notes

1. **Response Codes:**
    - `200`: Success
    - `404`: Card not found (for GET requests)
    - `500`: Internal server error

2. **Test Cards:** All test cards are pre-loaded in the database with the initialization script.

3. **Data Persistence:** Operations modify card balances. Reset the database to restore original balances.

4. **Logging:** All operations are logged and can be viewed in Kibana when using Docker Compose, Docker Swarm, or
   Kubernetes deployments.

## Environment Variables

For different deployment environments:

```bash
# Local MySQL
export BASE_URL="http://localhost:8080"

# Docker Compose
export BASE_URL="http://localhost:8080"

# Docker Swarm
export NODE_IP="192.168.1.100"
export BASE_URL="http://$NODE_IP:8080"

# Kubernetes (port-forward)
export BASE_URL="http://localhost:8080"
```
