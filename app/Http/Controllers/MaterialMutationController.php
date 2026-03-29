<?php

namespace App\Http\Controllers;

use App\Http\Requests\StoreMaterialMutationRequest;
use App\Services\MaterialMutationService;
use Illuminate\Http\JsonResponse;
use Exception;

class MaterialMutationController extends Controller
{
    public function __construct(
        private readonly MaterialMutationService $materialMutationService
    ) {}

    /**
     * Store a new material mutation.
     *
     * @param StoreMaterialMutationRequest $request
     * @return JsonResponse
     */
    public function store(StoreMaterialMutationRequest $request): JsonResponse
    {
        try {
            $data = $request->validated();
            $mutation = $this->materialMutationService->store($data);

            return response()->json([
                'success' => true,
                'message' => 'Material mutation berhasil ditambahkan.',
                'data' => $mutation,
            ], 201);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 400);
        }
    }

    /**
     * Get all material mutations.
     *
     * @return JsonResponse
     */
    public function index(): JsonResponse
    {
        try {
            $mutations = $this->materialMutationService->getAll();

            return response()->json([
                'success' => true,
                'data' => $mutations,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get material mutation by ID.
     *
     * @param int $id
     * @return JsonResponse
     */
    public function show(int $id): JsonResponse
    {
        try {
            $mutation = $this->materialMutationService->getById($id);

            return response()->json([
                'success' => true,
                'data' => $mutation,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 404);
        }
    }

    /**
     * Get mutations by material ID.
     *
     * @param int $materialId
     * @return JsonResponse
     */
    public function getByMaterial(int $materialId): JsonResponse
    {
        try {
            $mutations = $this->materialMutationService->getByMaterialId($materialId);

            return response()->json([
                'success' => true,
                'data' => $mutations,
            ]);
        } catch (Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 500);
        }
    }
}
