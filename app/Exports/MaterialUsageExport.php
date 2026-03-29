<?php

namespace App\Exports;

use App\Models\DailyMaterialUsage;
use Maatwebsite\Excel\Concerns\FromQuery;
use Maatwebsite\Excel\Concerns\Exportable;
use Maatwebsite\Excel\Concerns\WithHeadings;
use Maatwebsite\Excel\Concerns\WithMapping;
use Maatwebsite\Excel\Concerns\WithStyles;
use PhpOffice\PhpSpreadsheet\Worksheet\Worksheet;

class MaterialUsageExport implements FromQuery, WithHeadings, WithMapping, WithStyles
{
    use Exportable;

    protected array $filters;

    public function __construct(array $filters = [])
    {
        $this->filters = $filters;
    }

    public function query()
    {
        $query = DailyMaterialUsage::with(['dailyReport.project', 'material', 'rapItem']);

        if (isset($this->filters['daily_report_id'])) {
            $query->where('daily_report_id', $this->filters['daily_report_id']);
        }

        if (isset($this->filters['project_id'])) {
            $query->whereHas('dailyReport', function ($q) {
                $q->where('project_id', $this->filters['project_id']);
            });
        }

        if (isset($this->filters['material_id'])) {
            $query->where('material_id', $this->filters['material_id']);
        }

        if (isset($this->filters['date_from'])) {
            $query->whereHas('dailyReport', function ($q) {
                $q->where('date', '>=', $this->filters['date_from']);
            });
        }

        if (isset($this->filters['date_to'])) {
            $query->whereHas('dailyReport', function ($q) {
                $q->where('date', '<=', $this->filters['date_to']);
            });
        }

        return $query->orderBy('created_at', 'desc');
    }

    public function headings(): array
    {
        return [
            'ID',
            'Tanggal Laporan',
            'Proyek',
            'Material',
            'Satuan',
            'RAP Item',
            'Qty',
            'Total Biaya (Rp)',
            'Dibuat Pada',
        ];
    }

    public function map($materialUsage): array
    {
        return [
            $materialUsage->id,
            $materialUsage->dailyReport->date->format('d/m/Y'),
            $materialUsage->dailyReport->project->name ?? '-',
            $materialUsage->material->name ?? '-',
            $materialUsage->material->unit ?? '-',
            $materialUsage->rapItem->description ?? '-',
            number_format($materialUsage->qty, 2, ',', '.'),
            number_format($materialUsage->total_cost, 2, ',', '.'),
            $materialUsage->created_at->format('d/m/Y H:i:s'),
        ];
    }

    public function styles(Worksheet $sheet): array
    {
        return [
            // Style the first row as bold text
            1 => ['font' => ['bold' => true]],

            // Styling a specific column
            'A' => ['alignment' => ['horizontal' => 'left']],
            'H' => ['alignment' => ['horizontal' => 'right']],
        ];
    }
}
