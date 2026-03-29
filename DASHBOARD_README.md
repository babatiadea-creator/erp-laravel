# React Dashboard for ERP System

## Overview

This dashboard provides a comprehensive view of project costs and material usage with interactive charts and summary cards.

## Features

- **Line Chart**: Daily costs comparison (actual vs planned)
- **Pie Chart**: Top 5 material usage distribution
- **Summary Cards**:
    - Total Cost
    - Planned Cost
    - Actual Cost
    - Cost Variance
- **Projects Overview**: List of all projects with costs
- **Quick Statistics**: Key metrics at a glance

## Project Structure

```
resources/
├── js/
│   ├── app.js                          # Main React entry point
│   ├── Pages/
│   │   └── Dashboard.jsx               # Main dashboard page
│   └── Components/
│       └── Dashboard/
│           ├── SummaryCard.jsx         # Summary card component
│           ├── DailyCostChart.jsx      # Line chart for daily costs
│           └── MaterialUsageChart.jsx  # Pie chart for material usage
├── css/
│   └── app.css                         # Tailwind CSS with custom styles
└── views/
    └── dashboard.blade.php             # Blade template for dashboard
```

## API Endpoints Used

- `GET /api/dashboard` - Main dashboard data
- `GET /api/dashboard/daily-costs` - Daily costs for line chart
- `GET /api/dashboard/top-materials` - Top materials for pie chart
- `GET /api/dashboard/costs-per-project` - Costs per project

## Dependencies

- **React** ^19.2.4
- **ReactDOM** ^19.2.4
- **Recharts** ^3.8.1 (for charts)
- **Axios** ^1.11.0 (for API calls)
- **Tailwind CSS** ^4.0.0 (for styling)

## Installation & Setup

1. Install dependencies:

```bash
npm install
```

2. Build assets:

```bash
npm run build
```

3. Or run development server:

```bash
npm run dev
```

## Usage

### Access the Dashboard

Navigate to `/dashboard` in your browser to view the dashboard.

### Dashboard Components

#### SummaryCard

Displays key metrics with optional trend indicators:

```jsx
<SummaryCard
    title="Total Cost"
    value="Rp 1,000,000"
    subtitle="Overall project cost"
    trend="up"
    trendValue="5.2%"
/>
```

#### DailyCostChart

Line chart showing daily costs with actual vs planned comparison:

```jsx
<DailyCostChart data={dailyCosts} title="Daily Costs (Last 30 Days)" />
```

#### MaterialUsageChart

Pie chart showing top material usage:

```jsx
<MaterialUsageChart data={topMaterials} title="Top 5 Materials Usage" />
```

## Data Format

### Daily Costs Data

```javascript
[
    { date: '2026-03-01', actual: 150000, planned: 140000 },
    { date: '2026-03-02', actual: 180000, planned: 160000 },
    ...
]
```

### Top Materials Data

```javascript
[
    { name: 'Semen', value: 150 },
    { name: 'Besi', value: 120 },
    { name: 'Pasir', value: 200 },
    ...
]
```

### Dashboard Data

```javascript
{
    total_cost: 5000000,
    planned_cost: 4800000,
    actual_cost: 5200000,
    cost_variance: 8.33,
    projects: [...],
    total_reports: 45
}
```

## Customization

### Adding New Charts

1. Create a new component in `resources/js/Components/Dashboard/`
2. Import and use Recharts components
3. Add to Dashboard.jsx

### Modifying Styles

Edit `resources/css/app.css` to customize:

- Colors
- Fonts
- Spacing
- Animations

### API Integration

Update API calls in `Dashboard.jsx` to match your backend endpoints.

## Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## Notes

- Dashboard automatically loads data on mount
- Loading states are shown while fetching data
- Error handling with retry functionality
- Responsive design for mobile and desktop
- Currency formatting in Indonesian Rupiah (IDR)

## Troubleshooting

### Charts not displaying

- Ensure Recharts is properly installed
- Check browser console for errors
- Verify API endpoints are returning data

### Styling issues

- Clear browser cache
- Rebuild assets with `npm run build`
- Check Tailwind CSS is properly configured

### API errors

- Verify Laravel backend is running
- Check API routes are properly defined
- Ensure CORS is configured if needed
