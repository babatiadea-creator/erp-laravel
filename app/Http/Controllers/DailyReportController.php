<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreDailyReportRequest;
use App\Http\Requests\ApproveDailyReportRequest;
use App\Http\Requests\RejectDailyReportRequest;
use App\Services\DailyReportService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Exception;

class DailyReportController extends Controller
{
    public function __construct(
        private readonly DailyReportService $dailyReportService
    ) {}

    /**
     * Get list of daily reports with filters
     *
     * @param Request $request
     * @return JsonResponse
     */
    public function index(Request $request): JsonResponse
    {
        $filters = $request->only(['project_id', 'status', 'date_from', 'date_to', 'per_page']);
        $dailyReports = $this->dailyReportService->getPaginated($filters);

        return response()->json([
            'success' => true,
            'data' => $dailyReports,
        ]);
    }

    /**
     * Get daily report by ID
     *
     * @param int $id
     * @return JsonResponse
     */
    public function show(int $id): JsonResponse
    {
        try {
            $dailyReport = $this->dailyReportService->getById($id);

            return response()->json([
                'success' => true,
                'data' => $dailyReport,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 404);
        }
    }

    /**
     * Store a new daily report with material usages.
     *
     * @param StoreDailyReportRequest $request
     * @return JsonResponse
     */
    public function store(StoreDailyReportRequest $request): JsonResponse
    {
        $dailyReport = $this->dailyReportService->store($request->validated());

        return response()->json([
            'success' => true,
            'data' => $dailyReport,
        ]);
    }

    /**
     * Submit daily report for approval
     *
     * @param int $id
     * @return JsonResponse
     */
    public function submit(int $id): JsonResponse
    {
        try {
            $this->dailyReportService->submit($id);

            return response()->json([
                'success' => true,
                'message' => 'Report submitted',
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 422);
        }
    }

    /**
     * Approve daily report
     *
     * @param int $id
     * @param ApproveDailyReportRequest $request
     * @return JsonResponse
     */
    public function approve(int $id, ApproveDailyReportRequest $request): JsonResponse
    {
        try {
            $this->dailyReportService->approve($id, $request->notes);

            return response()->json([
                'success' => true,
                'message' => 'Laporan harian berhasil diapprove',
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 422);
        }
    }

    /**
     * Reject daily report
     *
     * @param int $id
     * @param RejectDailyReportRequest $request
     * @return JsonResponse
     */
    public function reject(int $id, RejectDailyReportRequest $request): JsonResponse
    {
        try {
            $this->dailyReportService->reject($id, $request->reason);

            return response()->json([
                'success' => true,
                'message' => 'Laporan harian berhasil direject',
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 422);
        }
    }
}
