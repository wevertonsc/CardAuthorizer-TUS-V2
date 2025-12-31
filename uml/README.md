# Card Authorizer - PlantUML Diagrams
## Server IP Collection Feature

This directory contains comprehensive UML diagrams documenting the Card Authorizer system with the newly implemented Server IP Collection feature.

## Table of Contents

1. [Class Diagram](#1-class-diagram)
2. [Sequence Diagram - Success](#2-sequence-diagram---successful-transaction)
3. [Sequence Diagram - Failure](#3-sequence-diagram---failed-transaction)
4. [Component Diagram](#4-component-diagram)
5. [Activity Diagram](#5-activity-diagram)
6. [Deployment Diagram](#6-deployment-diagram)
7. [Entity Relationship Diagram](#7-entity-relationship-diagram)
8. [Use Case Diagram](#8-use-case-diagram)
9. [State Diagram](#9-state-diagram)
10. [Package Diagram](#10-package-diagram)

---

## Diagram Files

### 1. Class Diagram
**File:** `01_class_diagram.puml`

**Purpose:** Shows the static structure of the system, including all classes, their attributes, methods, and relationships.

**Key Elements:**
- **ServerIpUtil** (NEW) - Utility class for IP collection
- **History** (MODIFIED) - Entity with new serverIp field
- **OperationService** (MODIFIED) - Enhanced with ServerIpUtil integration
- All repositories, entities, controllers, and utilities

**Use this diagram to:**
- Understand the overall class structure
- See relationships between classes
- Identify new and modified components
- Design new features or modifications

---

### 2. Sequence Diagram - Successful Transaction
**File:** `02_sequence_diagram_success.puml`

**Purpose:** Illustrates the complete flow of a successful transaction, including the new IP collection step.

**Key Phases:**
1. Validation Phase - All card and transaction validations
2. IP Collection Phase - ServerIpUtil.getServerIp() call
3. Processing Phase - Balance update and card save
4. History Creation Phase - History record creation with serverIp

**Use this diagram to:**
- Understand the transaction processing flow
- See when and how IP collection occurs
- Debug transaction issues
- Optimize performance bottlenecks

---

### 3. Sequence Diagram - Failed Transaction
**File:** `03_sequence_diagram_failed.puml`

**Purpose:** Shows what happens when a transaction fails validation.

**Key Points:**
- Demonstrates early termination on validation failure
- Shows that ServerIpUtil is NOT called for failed transactions
- No history record is created
- Error message is returned

**Use this diagram to:**
- Understand error handling flow
- Verify that IP collection only occurs for successful transactions
- Debug validation issues
- Design error recovery mechanisms

---

### 4. Component Diagram
**File:** `04_component_diagram.puml`

**Purpose:** Displays the high-level architecture and component organization.

**Layers:**
- Presentation Layer - REST Controllers
- Business Logic Layer - Services
- Utility Layer - Helper classes (including ServerIpUtil)
- Persistence Layer - Repositories
- Data Access Layer - Entities

**Use this diagram to:**
- Understand system architecture
- Plan component deployment
- Identify dependencies
- Design new features

---

### 5. Activity Diagram
**File:** `05_activity_diagram.puml`

**Purpose:** Shows the step-by-step flow of transaction processing as activities.

**Swimlanes:**
- Client
- Controller
- Service
- ServerIpUtil

**Key Partitions:**
- Validation Phase
- IP Collection Phase (highlighted)
- Processing Phase
- History Creation Phase (highlighted)

**Use this diagram to:**
- Understand business process flow
- Identify decision points
- Optimize process efficiency
- Train new team members

---

### 6. Deployment Diagram
**File:** `06_deployment_diagram.puml`

**Purpose:** Illustrates how the system is deployed in a production environment.

**Components:**
- Load Balancer (Nginx/HAProxy)
- Application Servers (3 instances with different IPs)
- Database Server (PostgreSQL)
- Monitoring Server (Prometheus/Grafana)

**Key Points:**
- Shows how each server has a unique IP
- Demonstrates ServerIpUtil capturing different IPs
- Illustrates centralized database storage

**Use this diagram to:**
- Plan production deployment
- Understand load distribution
- Design disaster recovery
- Configure monitoring

---

### 7. Entity Relationship Diagram
**File:** `07_erd_diagram.puml`

**Purpose:** Shows the database schema and table relationships.

**Tables:**
- client
- brand
- card
- messages
- history (with NEW server_ip field)

**Relationships:**
- Client has many Cards
- Brand categorizes many Cards
- Card generates many History records
- Messages describes many History records

**Use this diagram to:**
- Understand database structure
- Design database queries
- Plan schema migrations
- Optimize indexes

---

### 8. Use Case Diagram
**File:** `08_usecase_diagram.puml`

**Purpose:** Shows system functionality from users' perspective.

**Actors:**
- Cardholder - Initiates transactions
- System Administrator - Manages system
- Auditor - Reviews transaction history

**Key Use Cases:**
- Process Transaction (includes Collect Server IP)
- Analyze Server Distribution (uses Server IP data)
- Generate Audit Reports (enhanced by Server IP)

**Use this diagram to:**
- Define system requirements
- Plan user stories
- Design user interfaces
- Communicate with stakeholders

---

### 9. State Diagram
**File:** `09_state_diagram.puml`

**Purpose:** Shows the different states a transaction goes through during processing.

**States:**
- Received
- Validating
- IP Collection (NEW)
- Processing
- History Creation (MODIFIED)
- ValidationFailed
- Success

**Use this diagram to:**
- Understand transaction lifecycle
- Debug state transitions
- Design retry mechanisms
- Implement state machines

---

### 10. Package Diagram
**File:** `10_package_diagram.puml`

**Purpose:** Shows the organization of code into packages and their dependencies.

**Packages:**
- controller (Presentation)
- service (Business Logic)
- util (Utilities) - includes ServerIpUtil
- dao (Data Transfer)
- model (Domain Model) - includes modified History
- repo (Data Access)

**Use this diagram to:**
- Understand code organization
- Plan refactoring
- Manage dependencies
- Design module boundaries

---

## How to Use These Diagrams

### Viewing Diagrams

#### Option 1: PlantUML Online Server
1. Go to http://www.plantuml.com/plantuml/uml/
2. Copy the content of any .puml file
3. Paste into the text area
4. View the generated diagram

#### Option 2: Visual Studio Code
1. Install the "PlantUML" extension
2. Open any .puml file
3. Press Alt+D to preview

#### Option 3: IntelliJ IDEA
1. Install the "PlantUML integration" plugin
2. Open any .puml file
3. View the diagram in the preview pane

#### Option 4: Command Line
```bash
# Install PlantUML
sudo apt-get install plantuml

# Generate PNG images
plantuml *.puml

# Generate SVG images
plantuml -tsvg *.puml
```

### Generating Images

To generate high-quality images from all diagrams:

```bash
# PNG format
for file in *.puml; do
    plantuml -tpng "$file"
done

# SVG format (scalable)
for file in *.puml; do
    plantuml -tsvg "$file"
done

# Both formats
for file in *.puml; do
    plantuml -tpng "$file"
    plantuml -tsvg "$file"
done
```

### Embedding in Documentation

#### Markdown
```markdown
![Class Diagram](01_class_diagram.png)
```

#### HTML
```html
<img src="01_class_diagram.png" alt="Class Diagram" width="800">
```

#### Confluence/Wiki
Use the PlantUML macro or upload the generated images.

---

## Diagram Conventions

### Color Coding

- **LightYellow** - Entities/Domain Models
- **LightBlue** - Services/Presentation Layer
- **LightGreen** - Repositories/Persistence Layer
- **Pink** - Utilities
- **Orange** - Controllers
- **Wheat** - Data Access Objects

### Annotations

- **[NEW]** - Newly created component
- **[MODIFIED]** - Modified existing component
- **<<stereotype>>** - Component stereotype/role

### Relationships

- **Solid line with arrow** - Dependency/Association
- **Dashed line with arrow** - Include/Extend
- **Line with diamond** - Composition/Aggregation

---

## Maintenance

When updating the system:

1. **Code changes** - Update affected diagrams
2. **New features** - Create new sequence/activity diagrams
3. **Architecture changes** - Update component/deployment diagrams
4. **Database changes** - Update ERD
5. **New use cases** - Update use case diagram

### Diagram Update Checklist

- [ ] Identify which diagrams are affected
- [ ] Update .puml files
- [ ] Regenerate images
- [ ] Update documentation
- [ ] Review with team
- [ ] Commit changes to version control

---

## Related Documentation

- **EXECUTIVE_SUMMARY.md** - Project overview
- **IMPLEMENTATION_DETAILS.md** - Technical documentation
- **USAGE_GUIDE.md** - Usage examples and best practices

---

## Diagram Statistics

| Diagram Type | File | Lines | Complexity |
|-------------|------|-------|-----------|
| Class | 01_class_diagram.puml | ~180 | High |
| Sequence (Success) | 02_sequence_diagram_success.puml | ~120 | Medium |
| Sequence (Failed) | 03_sequence_diagram_failed.puml | ~80 | Low |
| Component | 04_component_diagram.puml | ~130 | Medium |
| Activity | 05_activity_diagram.puml | ~160 | High |
| Deployment | 06_deployment_diagram.puml | ~140 | Medium |
| ERD | 07_erd_diagram.puml | ~90 | Low |
| Use Case | 08_usecase_diagram.puml | ~100 | Medium |
| State | 09_state_diagram.puml | ~140 | High |
| Package | 10_package_diagram.puml | ~120 | Medium |

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0.0 | 2025-12-28 | Initial diagrams for Server IP Collection feature |

---

**Author:** Weverton de Souza Castanho  
**Institution:** TUS - Technology University Shannon - Athlone  
**Course:** Object-Oriented Programming I  
**Date:** December 28, 2025
