# Card Authorizer - MySQL Setup

## Quick Start

### Option 1: Create Database (Recommended)
```bash
mysql -u root -p < mysql_init_database.sql
```
Password: **[password]**

### Option 2: Automatic (Simpler!)
```bash
# Just create empty database
mysql -u root -p -e "CREATE DATABASE card_authorizer;"

# Then run
mvn test  # or mvn spring-boot:run
# Everything will be created automatically!
```

---

## Use

```bash
# Tests (always works!)
mvn test

# Development
mvn spring-boot:run

# Complete build
mvn clean install
```

---

## Result

### Tests:
```
Tests run: 104, Failures: 0, Errors: 0, Skipped: 0
BUILD SUCCESS
```

### Postman:
```json
{
  "id": 6,
  "message": "SUCCESS"
}
```

---

## Test Cards (11 total)

### Main cards for Postman:

| Brand | Number | CVV | Balance |
|-------|--------|-----|---------|
| Visa | 4532015112830366 | 123 | 5000.00 |
| Mastercard | 5425233430109903 | 654 | 3000.00 |
| Amex | 378282246310005 | 1234 | 20000.00 |

---

## Reset Data

```bash
mysql -u root -p < mysql_init_database.sql
```

---

## Configuration

**Single database:** `card_authorizer`  
**Used in:** Development, Tests, Production  
**No separate profiles!**

---

## Common Problem

**"Test card should exist"**

Solution:
```bash
mysql -u root -p < mysql_init_database.sql
```

---

## Files

- mysql_init_database.sql - Initialization script

---

**Status:** MySQL Single Configuration Ready
