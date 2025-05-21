import React from 'react';
import './Sidebar.css';

const Sidebar = () => (
  <aside className="sidebar">
    <div className="sidebar-section">
      <h2>Last 5 Opened PDFs</h2>
      <ul className="recent-pdfs">
        <li>Documentation.pdf</li>
        <li>Harsh_Kashyap.pdf</li>
        <li>PDF Story.pdf</li>
      </ul>
    </div>
    <div className="sidebar-section">
      <h3>AI Budget</h3>
      <div className="ai-budget-bar">
        <span>6 calls remaining today</span>
        <div className="budget-bar">
          <div className="budget-fill" style={{width: '60%'}}></div>
        </div>
        <span className="budget-label">Resets daily at midnight</span>
      </div>
    </div>
  </aside>
);

export default Sidebar; 