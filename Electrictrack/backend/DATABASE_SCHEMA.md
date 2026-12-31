# ElectricTrack MongoDB Database Design

Database name: `electrictrack`

```mermaid
erDiagram
    USERS ||--o{ FAVORITES : saves
    STATIONS ||--o{ FAVORITES : saved_in
    USERS ||--o{ REVIEWS : writes
    STATIONS ||--o{ REVIEWS : receives

    USERS {
        ObjectId _id PK
        String name
        String email UK
        String phone
        String passwordHash
        Date createdAt
        Date updatedAt
    }

    STATIONS {
        ObjectId _id PK
        String name
        String address
        String city
        Object location "latitude, longitude"
        Array connectorTypes
        String chargingType "AC Standard | DC Fast | Ultra Fast"
        Number powerKw
        Number pricePerKwh
        String availableTimings
        String userNotes
        Number totalSlots
        Number availableSlots
        String status "Available | Busy | Offline"
        Date createdAt
        Date updatedAt
    }

    FAVORITES {
        ObjectId _id PK
        ObjectId userId FK
        ObjectId stationId FK
        Date createdAt
        Date updatedAt
    }

    REVIEWS {
        ObjectId _id PK
        ObjectId stationId FK
        ObjectId userId FK
        String userName
        Number rating "1-5"
        String comment
        String note
        Date createdAt
        Date updatedAt
    }
```

## Collections

### 1. `users` (`src/models/User.js`)
| Field | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `_id` | ObjectId | Primary Key | Auto-generated user ID |
| `name` | String | Required, trimmed | User's full name |
| `email` | String | Required, unique, lowercase | Login email address |
| `phone` | String | Required, trimmed | User's phone number |
| `passwordHash` | String | Required | Salted `scrypt` password hash |
| `createdAt` / `updatedAt` | Date | Auto | Timestamps |

### 2. `stations` (`src/models/Station.js`)
| Field | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `_id` | ObjectId | Primary Key | Auto-generated station ID |
| `name` | String | Required, trimmed | Station name |
| `address` | String | Required, trimmed | Street address |
| `city` | String | Required, trimmed | City name for location filter |
| `location.latitude` | Number | Required | Map latitude |
| `location.longitude` | Number | Required | Map longitude |
| `connectorTypes` | [String] | Default `['Type 2', 'CCS2']` | Compatible connectors |
| `chargingType` | String | Enum | `AC Standard`, `DC Fast`, `Ultra Fast` |
| `powerKw` | Number | Min `1`, default `50` | Charging speed in kW |
| `pricePerKwh` | Number | Min `0`, default `15` | Rate per kWh |
| `availableTimings` | String | Default `'24/7'` | Opening hours |
| `userNotes` | String | Default `''` | Default station notes/tips |
| `totalSlots` | Number | Min `1`, default `4` | Total charging bays |
| `availableSlots` | Number | Min `0`, default `4` | Currently open bays |
| `status` | String | Enum | `Available`, `Busy`, `Offline` |
| `createdAt` / `updatedAt` | Date | Auto | Timestamps |

### 3. `favorites` (`src/models/Favorite.js`)
| Field | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `_id` | ObjectId | Primary Key | Auto-generated favorite ID |
| `userId` | ObjectId | Required, ref `User`, indexed | User who saved the station |
| `stationId` | ObjectId | Required, ref `Station`, indexed | Saved EV charging station |
| `createdAt` / `updatedAt` | Date | Auto | Timestamps |

- Unique compound index on `{ userId: 1, stationId: 1 }` prevents duplicate saves.

### 4. `reviews` (`src/models/Review.js`)
| Field | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `_id` | ObjectId | Primary Key | Auto-generated review ID |
| `stationId` | ObjectId | Required, ref `Station`, indexed | Station being reviewed |
| `userId` | ObjectId | Optional, ref `User` | Reviewer user ID (if logged in) |
| `userName` | String | Required, default `'EV Driver'` | Display name |
| `rating` | Number | Required, `1`–`5` | Star rating |
| `comment` | String | Required, trimmed | Review feedback text |
| `note` | String | Default `''` | Quick driver note (parking/tips) |
| `createdAt` / `updatedAt` | Date | Auto | Timestamps |
