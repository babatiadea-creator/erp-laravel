# Multi-Division Implementation

## Overview

Added multi-division support to the Laravel ERP system. This allows data to be organized by divisions (Project, Quarry, Equipment).

## Database Changes

### New Table: `divisions`

- `id` - Primary key
- `name` - Division name (Project, Quarry, Equipment)
- `code` - Unique division code (PRJ, QRY, EQP)
- `description` - Optional description
- `is_active` - Boolean flag for active status
- `timestamps` - Created/updated timestamps

### Updated Tables

#### `projects` table

- Added `division_id` (foreign key to divisions table, nullable)

#### `materials` table

- Added `division_id` (foreign key to divisions table, nullable)

#### `equipment_usages` table

- Added `division_id` (foreign key to divisions table, nullable)

## Model Changes

### New Model: `Division`

Location: `app/Models/Division.php`

Relations:

- `projects()` - HasMany to Project
- `materials()` - HasMany to Material
- `equipmentUsages()` - HasMany to EquipmentUsage

### Updated Models

#### `Project` Model

- Added `division_id` to fillable
- Added `division()` - BelongsTo Division relation

#### `Material` Model

- Added `division_id` to fillable
- Added `division()` - BelongsTo Division relation

#### `EquipmentUsage` Model

- Added `division_id` to fillable
- Added `division()` - BelongsTo Division relation

## Migrations

1. `2026_03_29_000001_create_divisions_table.php` - Creates divisions table
2. `2026_03_29_000002_add_division_id_to_projects_table.php` - Adds division_id to projects
3. `2026_03_29_000003_add_division_id_to_materials_table.php` - Adds division_id to materials
4. `2026_03_29_000004_add_division_id_to_equipment_usages_table.php` - Adds division_id to equipment_usages

## Seeder

### `DivisionSeeder`

Location: `database/seeders/DivisionSeeder.php`

Seeds default divisions:

- Project (PRJ)
- Quarry (QRY)
- Equipment (EQP)

The seeder is automatically called from `DatabaseSeeder`.

## Usage

### Running Migrations

```bash
php artisan migrate
```

### Running Seeders

```bash
php artisan db:seed
```

Or specifically:

```bash
php artisan db:seed --class=DivisionSeeder
```

### Example Usage in Code

#### Get all projects for a division

```php
$division = Division::where('code', 'PRJ')->first();
$projects = $division->projects;
```

#### Get division for a project

```php
$project = Project::find(1);
$division = $project->division;
```

#### Filter materials by division

```php
$materials = Material::where('division_id', $divisionId)->get();
```

#### Create a project with division

```php
$project = Project::create([
    'division_id' => 1,
    'name' => 'New Project',
    'start_date' => now(),
]);
```

## Notes

- All `division_id` fields are **nullable** for backward compatibility
- Foreign keys use `nullOnDelete()` - if a division is deleted, the division_id becomes null
- Indexes added on all `division_id` columns for query performance
- The `is_active` flag on divisions allows soft-disabling divisions without deletion
