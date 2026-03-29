import React, { useState, useEffect } from "react";
import axios from "axios";

const DailyReportApproval = () => {
    const [dailyReports, setDailyReports] = useState([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState(null);
    const [actionLoading, setActionLoading] = useState({});

    useEffect(() => {
        fetchDailyReports();
    }, []);

    const fetchDailyReports = async () => {
        try {
            setLoading(true);
            setError(null);
            const response = await axios.get("/api/daily-reports", {
                params: {
                    per_page: 50,
                },
            });

            if (response.data.success) {
                setDailyReports(response.data.data.data || []);
            }
        } catch (err) {
            console.error("Error fetching daily reports:", err);
            setError("Failed to load daily reports. Please try again.");
        } finally {
            setLoading(false);
        }
    };

    const handleApprove = async (reportId) => {
        try {
            setActionLoading((prev) => ({ ...prev, [reportId]: "approving" }));
            const response = await axios.post(
                `/api/daily-reports/${reportId}/approve`,
            );

            if (response.data.success) {
                await fetchDailyReports();
            }
        } catch (err) {
            console.error("Error approving report:", err);
            alert(
                err.response?.data?.message ||
                    "Failed to approve report. Please try again.",
            );
        } finally {
            setActionLoading((prev) => ({ ...prev, [reportId]: null }));
        }
    };

    const handleReject = async (reportId) => {
        const reason = prompt("Please provide a rejection reason:");
        if (!reason) return;

        try {
            setActionLoading((prev) => ({ ...prev, [reportId]: "rejecting" }));
            const response = await axios.post(
                `/api/daily-reports/${reportId}/reject`,
                { reason },
            );

            if (response.data.success) {
                await fetchDailyReports();
            }
        } catch (err) {
            console.error("Error rejecting report:", err);
            alert(
                err.response?.data?.message ||
                    "Failed to reject report. Please try again.",
            );
        } finally {
            setActionLoading((prev) => ({ ...prev, [reportId]: null }));
        }
    };

    const getStatusBadge = (status) => {
        const statusConfig = {
            draft: {
                bg: "bg-gray-100",
                text: "text-gray-800",
                label: "Draft",
            },
            submitted: {
                bg: "bg-yellow-100",
                text: "text-yellow-800",
                label: "Submitted",
            },
            approved: {
                bg: "bg-green-100",
                text: "text-green-800",
                label: "Approved",
            },
            rejected: {
                bg: "bg-red-100",
                text: "text-red-800",
                label: "Rejected",
            },
        };

        const config = statusConfig[status] || statusConfig.draft;

        return (
            <span
                className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${config.bg} ${config.text}`}
            >
                {config.label}
            </span>
        );
    };

    const formatDate = (dateString) => {
        return new Date(dateString).toLocaleDateString("id-ID", {
            year: "numeric",
            month: "long",
            day: "numeric",
        });
    };

    if (loading) {
        return (
            <div className="bg-white rounded-lg shadow-md p-6 border border-gray-200">
                <h2 className="text-xl font-semibold text-gray-900 mb-4">
                    Daily Report Approval
                </h2>
                <div className="animate-pulse space-y-4">
                    {[1, 2, 3, 4, 5].map((i) => (
                        <div
                            key={i}
                            className="h-16 bg-gray-200 rounded-lg"
                        ></div>
                    ))}
                </div>
            </div>
        );
    }

    if (error) {
        return (
            <div className="bg-white rounded-lg shadow-md p-6 border border-gray-200">
                <h2 className="text-xl font-semibold text-gray-900 mb-4">
                    Daily Report Approval
                </h2>
                <div className="bg-red-50 border border-red-200 rounded-lg p-4 text-center">
                    <p className="text-red-600 mb-3">{error}</p>
                    <button
                        onClick={fetchDailyReports}
                        className="bg-red-600 text-white px-4 py-2 rounded hover:bg-red-700 transition-colors"
                    >
                        Retry
                    </button>
                </div>
            </div>
        );
    }

    return (
        <div className="bg-white rounded-lg shadow-md p-6 border border-gray-200">
            <div className="flex justify-between items-center mb-6">
                <h2 className="text-xl font-semibold text-gray-900">
                    Daily Report Approval
                </h2>
                <button
                    onClick={fetchDailyReports}
                    className="text-blue-600 hover:text-blue-800 text-sm font-medium"
                >
                    Refresh
                </button>
            </div>

            {dailyReports.length === 0 ? (
                <div className="text-center py-8">
                    <p className="text-gray-500">No daily reports found</p>
                </div>
            ) : (
                <div className="overflow-x-auto">
                    <table className="min-w-full divide-y divide-gray-200">
                        <thead className="bg-gray-50">
                            <tr>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    ID
                                </th>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    Date
                                </th>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    Status
                                </th>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    Project
                                </th>
                                <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    Actions
                                </th>
                            </tr>
                        </thead>
                        <tbody className="bg-white divide-y divide-gray-200">
                            {dailyReports.map((report) => (
                                <tr
                                    key={report.id}
                                    className="hover:bg-gray-50"
                                >
                                    <td className="px-6 py-4 whitespace-nowrap text-sm font-medium text-gray-900">
                                        #{report.id}
                                    </td>
                                    <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                                        {formatDate(report.date)}
                                    </td>
                                    <td className="px-6 py-4 whitespace-nowrap">
                                        {getStatusBadge(report.status)}
                                    </td>
                                    <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                                        {report.project?.name || "-"}
                                    </td>
                                    <td className="px-6 py-4 whitespace-nowrap text-sm font-medium">
                                        {report.status === "submitted" && (
                                            <div className="flex space-x-2">
                                                <button
                                                    onClick={() =>
                                                        handleApprove(report.id)
                                                    }
                                                    disabled={
                                                        actionLoading[
                                                            report.id
                                                        ] === "approving"
                                                    }
                                                    className="bg-green-600 text-white px-3 py-1.5 rounded text-xs font-medium hover:bg-green-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
                                                >
                                                    {actionLoading[
                                                        report.id
                                                    ] === "approving"
                                                        ? "Approving..."
                                                        : "Approve"}
                                                </button>
                                                <button
                                                    onClick={() =>
                                                        handleReject(report.id)
                                                    }
                                                    disabled={
                                                        actionLoading[
                                                            report.id
                                                        ] === "rejecting"
                                                    }
                                                    className="bg-red-600 text-white px-3 py-1.5 rounded text-xs font-medium hover:bg-red-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
                                                >
                                                    {actionLoading[
                                                        report.id
                                                    ] === "rejecting"
                                                        ? "Rejecting..."
                                                        : "Reject"}
                                                </button>
                                            </div>
                                        )}
                                        {report.status !== "submitted" && (
                                            <span className="text-gray-400">
                                                No actions available
                                            </span>
                                        )}
                                    </td>
                                </tr>
                            ))}
                        </tbody>
                    </table>
                </div>
            )}
        </div>
    );
};

export default DailyReportApproval;
