## Overview

This PR introduces two Clarity smart contracts that work together to model and analyze calendar overbooking scenarios on the Stacks blockchain.

## What's New

### Polite Cancel Template Orchestrator

A comprehensive contract for managing cancellation templates and tracking usage patterns:

**Core Features:**
- Create and store customizable cancellation message templates
- Categorize templates by excuse type (emergency, illness, conflict, etc.)
- Track template usage statistics across the platform
- Maintain user-specific cancellation history
- Generate category-based analytics

**Key Functions:**
- `create-template`: Register new cancellation templates with custom messages
- `use-template`: Apply a template to record a cancellation event
- `update-template`: Modify existing templates (creator-only)
- `deactivate-template`: Disable templates without deletion
- `get-category-stats`: Retrieve usage metrics by category

**Data Structures:**
- Templates map with message, category, creator, and usage count
- User cancellation history with timestamps and notes
- Category statistics for pattern analysis

### Travel Time Teleportation Assumption

A contract that quantifies unrealistic travel time assumptions in meeting scheduling:

**Core Features:**
- Register travel routes with realistic commute times
- Schedule commutes with assumed travel times
- Calculate feasibility scores comparing realistic vs. assumed times
- Flag impossible travel assumptions (< 15 minutes threshold)
- Track user patterns across optimistic, realistic, and impossible categories

**Key Functions:**
- `register-route`: Define origin-destination pairs with realistic travel times
- `schedule-commute`: Record a planned commute with assumed time
- `calculate-feasibility-score`: Compute percentage feasibility (0-100)
- `get-user-stats`: Retrieve individual scheduling pattern analytics
- `get-location-stats`: View statistics for specific locations

**Data Structures:**
- Travel routes indexed by location pairs
- Scheduled commutes with feasibility scores
- User assumption statistics tracking all three categories
- Location-based analytics for origin and destination usage

## Implementation Details

**Contract Specifications:**
- Both contracts exceed 150 lines of clean Clarity code
- No cross-contract calls or trait dependencies
- Independent state management for modular usage
- Comprehensive error handling with descriptive constants
- Read-only functions for efficient data queries

**Testing:**
- Contracts pass `clarinet check` validation
- TypeScript test files generated for both contracts
- Ready for unit test implementation

**Configuration:**
- Updated Clarinet.toml with both contract definitions
- Proper contract naming following specifications
- Development branch workflow maintained

## Technical Architecture

### Data Flow - Cancellation Templates
1. User creates template with message and category
2. Template stored with unique ID and metadata
3. Category statistics updated automatically
4. Template can be used multiple times by any user
5. Usage increments counters and records history

### Data Flow - Travel Time Analysis
1. Route registered with realistic travel time
2. Location pair indexed for quick lookup
3. User schedules commute with assumed time
4. Feasibility score calculated on-chain
5. Statistics updated based on score thresholds
6. Impossible assumptions flagged and counted

## Security Considerations

- Template creators have exclusive update/deactivate rights
- Route creators can modify realistic times
- Input validation on all public functions
- Proper authorization checks using tx-sender
- Error constants for clear failure modes

## Contract Metrics

**polite-cancel-template-orchestrator.clar:**
- 235 lines of Clarity code
- 5 data maps for comprehensive tracking
- 8 read-only query functions
- 4 public state-changing functions
- 2 private helper functions

**travel-time-teleportation-assumption.clar:**
- 324 lines of Clarity code
- 6 data maps for detailed analytics
- 10 read-only query functions
- 3 public state-changing functions
- 3 private helper functions

## Future Enhancements

Potential additions for future iterations:
- Template popularity rankings
- Route recommendation engine based on usage
- Bulk template operations
- Advanced analytics dashboards
- Integration with calendar systems
- Social features for sharing templates

## Development Notes

- All code follows Clarity best practices
- String limits set appropriately (500 for messages, 100 for locations)
- Uint counters for scalable ID generation
- Map-based storage for efficient queries
- Block height timestamps for temporal tracking
