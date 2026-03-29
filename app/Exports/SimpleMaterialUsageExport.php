<?php

namespace App\Exports;

use App\Models\DailyMaterialUsage;
use Maatwebsite\Excel\Concerns\FromQuery;
use Maatwebsite\Excel\Concerns\Exportable;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;
use Maatwebsite\Excel\Concerns\WithStyles;
use PhpOffice\PhpSpreadsheet\Worksheet\Worksheet;

class SimpleMaterialUsageExport implements FromQuery, WithHeadings, WithMapping, WithStyles
{
    use Exportable;

    protected array $filters;

    public function __construct(array $filters = [])
    {
        $this->filters = $filters;
    }

    public function query()
    {
        $query = DailyMaterialUsage::query()
            ->join('daily_reports', 'daily_material_usages.daily_report_id', '=', 'daily_reports.id')
            ->join('materials', 'daily_material_usages.material_id', '=', 'materials.id')
            ->select(
                'daily_reports.date',
                'materials.name as material_name',
                'daily_material_usages.qty'
            );

        if (isset($this->filters['project_id'])) {
            $query->where('daily_reports.project_id', $this->filters['project_id']);
        }

        if (isset($this->filters['material_id'])) {
            $query->where('daily_material_usages.material_id', $this->filters['material_id']);
        }

        if (isset($this->filters['date_from'])) {
            $query->where('daily_reports.date', '>=', $this->filters['date_from']);
        }

        if (isset($this->filters['date_to'])) {
            $query->where('daily_reports.date', '<=', $this->filters['date_to']);
        }

        return $query->orderBy('daily_reports.date', 'desc');
    }

    public function headings(): array
    {
        return [
            'Date',
            'Material',
            'Quantity',
        ];
    }

    public function map($row): array
    {
        return [
            $row->date->format('d/m/Y'),
            $row->material_name,
            number_format($row->qty, 2, ',', '.'),
        ];
    }

    public function styles(Worksheet $sheet): array
    {
        return [
            1 => ['font' => ['bold' => true]],
            'A' => ['alignment' => ['horizontal' => 'left']],
            'C' => ['alignment' => ['horizontal' => 'right']],
        ];
    }
}
