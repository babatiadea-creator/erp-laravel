<?php

namespace App\Http\Controllers;

use App\Exports\ExampleExport;
use App\Models\User;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\Request;
use Maatwebsite\Excel\Facades\Excel;

class ExportController extends Controller
{
    /**
     * Export data to Excel
     *
     * @param Request $request
     * @return \Symfony\Component\HttpFoundation\BinaryFileResponse
     */
    public function exportExcel(Request $request)
    {
        $data = User::all();

        return Excel::download(
            new ExampleExport($data),
            'users-' . date('Y-m-d') . '.xlsx'
        );
    }

    /**
     * Export data to CSV
     *
     * @param Request $request
     * @return \Symfony\Component\HttpFoundation\BinaryFileResponse
     */
    public function exportCsv(Request $request)
    {
        $data = User::all();

        return Excel::download(
            new ExampleExport($data),
            'users-' . date('Y-m-d') . '.csv',
            \Maatwebsite\Excel\Excel::CSV
        );
    }

    /**
     * Export data to PDF using DomPDF
     *
     * @param Request $request
     * @return \ Barryvdh\DomPDF\PDF
     */
    public function exportPdf(Request $request)
    {
        $data = User::all();

        $pdf = Pdf::loadView('exports.users-pdf', [
            'users' => $data,
            'title' => 'Daftar Users',
            'date' => date('d/m/Y H:i'),
        ]);

        // Set paper size and orientation
        $pdf->setPaper('a4', 'portrait');

        return $pdf->download('users-' . date('Y-m-d') . '.pdf');
    }

    /**
     * Preview PDF in browser
     *
     * @param Request $request
     * @return \Barryvdh\DomPDF\PDF
     */
    public function previewPdf(Request $request)
    {
        $data = User::all();

        $pdf = Pdf::loadView('exports.users-pdf', [
            'users' => $data,
            'title' => 'Daftar Users',
            'date' => date('d/m/Y H:i'),
        ]);

        $pdf->setPaper('a4', 'portrait');

        return $pdf->stream('users-preview.pdf');
    }
}
