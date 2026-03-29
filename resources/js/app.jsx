import './bootstrap';
import React from 'react';
import { createRoot } from 'react-dom/client';
import Dashboard from './Pages/Dashboard';
import '../css/app.css';

// Mount React app
const container = document.getElementById('app');
if (container) {
    const root = createRoot(container);
    root.render(<Dashboard />);
}