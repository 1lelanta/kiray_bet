# Checking the Firestore security rules

The emulator suite runs the automated checks in `rules_test/`, including the
Reports `get` and `list` cases below. Run it with `cd rules_test && npm ci &&
npm test` after changing rules. The table remains a manual Rules Playground
checklist for the remaining rules.

Each row is one playground request. "Allowed" and "Denied" are the expected
results.

| # | Request | As | Expected |
|---|---|---|---|
| 1 | get `/databases/(default)/documents/listings/bole-01` | not signed in | Allowed |
| 2 | create `/listings/new-1` with `ownerId` = the owner's UID | owner | Allowed |
| 3 | create `/listings/new-2` with `ownerId` = another UID | owner | Denied |
| 4 | create `/listings/new-3` | tenant | Denied |
| 5 | update `/listings/bole-01` (owner of the listing) | owner | Allowed |
| 6 | update `/listings/bole-01` changing only `status` and `updatedAt` | admin | Allowed |
| 7 | update `/listings/bole-01` changing `title` | admin | Denied |
| 8 | get `/users/<tenant UID>` | the tenant | Allowed |
| 9 | get `/users/<tenant UID>` | the owner | Denied |
| 10 | create `/users/<new UID>` with `role` = `admin` | that user | Denied |
| 11 | update `/users/<tenant UID>` changing `role` | the tenant | Denied |
| 12 | create `/viewingRequests/v1` with `tenantId` = the tenant's UID and `status` = `pending` | tenant | Allowed |
| 13 | create `/viewingRequests/v2` as an owner | owner | Denied |
| 14 | get `/viewingRequests/v1` | an unrelated user | Denied |
| 15 | update `/viewingRequests/v1` changing only `status` to `accepted` | the listing's owner | Allowed |
| 16 | update `/viewingRequests/v1` changing only `status` to `accepted` | the tenant | Denied |
| 17 | update `/viewingRequests/v1` changing only `status` to `cancelled` | the tenant | Allowed |
| 18 | create `/reports/r1` with `reporterId` = own UID and `resolved` = false | any signed-in user | Allowed |
| 19 | update `/reports/r1` changing only `resolved` | admin | Allowed |
| 20 | update `/reports/r1` changing only `resolved` | the reporter | Denied |
| 21 | get `/reports/r1` | an unrelated user | Denied |
| 21a | list `/reports` with `reporterId` = own UID | reporter | Allowed |
| 21b | list `/reports` without a reporter filter | reporter | Denied |
| 21c | list `/reports` | admin | Allowed |
| 22 | write `/users/<tenant UID>/favorites/bole-01` | the tenant | Allowed |
| 23 | write `/users/<tenant UID>/favorites/bole-01` | the owner | Denied |
| 24 | get `/somethingElse/x` | anyone | Denied |

