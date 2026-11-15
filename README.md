# Surgam Capital Database

Database schema, migrations, and Drizzle ORM definitions for Surgam Capital.

## Structure
- `drizzle/schema.ts` - Database table definitions
- `drizzle/relations.ts` - Entity relations
- `drizzle/0000_elite_eternals.sql` - Base SQL migration
- `drizzle/meta/` - Migration journal and snapshots
- `drizzle.config.ts` - Drizzle Kit configuration

## Usage

### 1. Set Environment Variable
Create a `.env` file with your MySQL connection string:
```env
DATABASE_URL=mysql://root:password@localhost:3306/surgamcapital
```

### 2. Generate Migrations
```bash
pnpm db:generate
```

### 3. Apply Migrations
```bash
pnpm db:migrate
```

### 4. Drizzle Studio (Visual DB Browser)
```bash
pnpm db:studio
```
