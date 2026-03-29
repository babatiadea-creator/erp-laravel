# Advanced Dashboard API Documentation

## Endpoint

```
GET /api/dashboard/advanced/{project_id}
```

## Description

Endpoint ini memberikan data dashboard advanced untuk project tertentu, termasuk:

- Daily costs dari RAP details (berdasarkan tanggal)
- Top 5 materials berdasarkan quantity
- Total cost dari RAP details

## Parameters

| Parameter  | Type    | Required | Description     |
| ---------- | ------- | -------- | --------------- |
| project_id | integer | Yes      | ID dari project |

## Response

### Success Response (200)

```json
{
    "success": true,
    "data": {
        "project_id": 1,
        "project_name": "Project ABC",
        "daily_costs": [
            {
                "date": "2026-03-01",
                "total": 100000
            },
            {
                "date": "2026-03-02",
                "total": 150000
            }
        ],
        "top_materials": [
            {
                "material_name": "Sirtu",
                "total_qty": 500
            },
            {
                "material_name": "Semen",
                "total_qty": 300
            }
        ],
        "total_cost": 1000000
    }
}
```

### Error Response (404)

```json
{
    "success": false,
    "message": "No query results for model [App\\Models\\Project] {project_id}"
}
```

## Implementation Details

### 1. DashboardController

Method: `getAdvancedDashboard(int $projectId)`

```php
public function getAdvancedDashboard(int $projectId): JsonResponse
{
    try {
        $dashboard = $this->dashboardService->getAdvancedDashboard($projectId);

        return response()->json([
            'success' => true,
            'data' => $dashboard,
        ]);
    } catch (Exception $e) {
        return response()->json([
            'success' => false,
            'message' => $e->getMessage(),
        ], 404);
    }
}
```

### 2. DashboardService

#### Main Method: `getAdvancedDashboard(int $projectId)`

```php
public function getAdvancedDashboard(int $projectId): array
{
    try {
        // Verify project exists
        $project = Project::findOrFail($projectId);

        // Get all data in parallel with efficient queries
        $dailyCosts = $this->getDailyCostsFromRAP($projectId);
        $topMaterials = $this->getTopMaterialsByProject($projectId);
        $totalCost = $this->getTotalCostFromRAP($projectId);

        $result = [
            'project_id' => $projectId,
            'project_name' => $project->name,
            'daily_costs' => $dailyCosts,
            'top_materials' => $topMaterials,
            'total_cost' => $totalCost,
        ];

        Log::info('Advanced dashboard generated', [
            'project_id' => $projectId,
            'result' => $result
        ]);

        return $result;
    } catch (Exception $e) {
        Log::error('Failed to get advanced dashboard', [
            'project_id' => $projectId,
            'error' => $e->getMessage()
        ]);

        throw new Exception('Gagal mengambil advanced dashboard: ' . $e->getMessage());
    }
}
```

#### Helper Method: `getDailyCostsFromRAP(int $projectId)`

Mengambil daily costs dari RAP details, di-group berdasarkan tanggal:

```php
protected function getDailyCostsFromRAP(int $projectId): array
{
    return RAPDetail::join('rap_items', 'rap_details.rap_item_id', '=', 'rap_items.id')
        ->where('rap_items.project_id', $projectId)
        ->select(
            DB::raw('DATE(rap_details.created_at) as date'),
            DB::raw('SUM(rap_details.actual_cost) as total')
        )
        ->groupBy(DB::raw('DATE(rap_details.created_at)'))
        ->orderBy('date')
        ->get()
        ->map(function ($item) {
            return [
                'date' => $item->date,
                'total' => (float) $item->total,
            ];
        })
        ->toArray();
}
```

#### Helper Method: `getTopMaterialsByProject(int $projectId)`

Mengambil top 5 materials berdasarkan quantity:

```php
protected function getTopMaterialsByProject(int $projectId): array
{
    return DailyMaterialUsage::join('materials', 'daily_material_usages.material_id', '=', 'materials.id')
        ->join('daily_reports', 'daily_material_usages.daily_report_id', '=', 'daily_reports.id')
        ->where('daily_reports.project_id', $projectId)
        ->select(
            'materials.name as material_name',
            DB::raw('SUM(daily_material_usages.qty) as total_qty')
        )
        ->groupBy('materials.id', 'materials.name')
        ->orderByDesc('total_qty')
        ->limit(5)
        ->get()
        ->map(function ($item) {
            return [
                'material_name' => $item->material_name,
                'total_qty' => (float) $item->total_qty,
            ];
        })
        ->toArray();
}
```

#### Helper Method: `getTotalCostFromRAP(int $projectId)`

Mengambil total cost dari RAP details:

```php
protected function getTotalCostFromRAP(int $projectId): float
{
    return (float) RAPDetail::join('rap_items', 'rap_details.rap_item_id', '=', 'rap_items.id')
        ->where('rap_items.project_id', $projectId)
        ->sum('rap_details.actual_cost');
}
```

## Database Tables Used

### 1. rap_details

- `id`
- `rap_item_id` (FK to rap_items)
- `actual_cost`
- `created_at`

### 2. rap_items

- `id`
- `project_id` (FK to projects)

### 3. daily_material_usages

- `id`
- `daily_report_id` (FK to daily_reports)
- `material_id` (FK to materials)
- `qty`

### 4. materials

- `id`
- `name`

### 5. daily_reports

- `id`
- `project_id` (FK to projects)

## Query Optimization

1. **Daily Costs Query**: Menggunakan JOIN antara `rap_details` dan `rap_items` untuk filter berdasarkan `project_id`
2. **Top Materials Query**: Menggunakan JOIN antara `daily_material_usages`, `materials`, dan `daily_reports` untuk filter berdasarkan `project_id`
3. **Total Cost Query**: Menggunakan JOIN yang sama dengan daily costs untuk konsistensi

## Usage Example

### cURL

```bash
curl -X GET "http://your-domain.com/api/dashboard/advanced/1" \
  -H "Accept: application/json"
```

### JavaScript (Axios)

```javascript
axios
    .get("/api/dashboard/advanced/1")
    .then((response) => {
        console.log(response.data);
    })
    .catch((error) => {
        console.error(error);
    });
```

### PHP (Guzzle)

```php
$client = new GuzzleHttp\Client();
$response = $client->get('http://your-domain.com/api/dashboard/advanced/1');
$data = json_decode($response->getBody(), true);
```

## Notes

- Endpoint ini memerlukan `project_id` yang valid
- Jika project tidak ditemukan, akan mengembalikan error 404
- Semua nilai cost dalam format float
- Semua nilai quantity dalam format float
- Response selalu dalam format JSON dengan struktur `success` dan `data`
