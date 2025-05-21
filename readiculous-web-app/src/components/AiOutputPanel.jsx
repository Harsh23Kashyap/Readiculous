import React, { useState } from 'react';
import './AiOutputPanel.css';

const TABS = ['Ask', 'Question', 'Summary'];

const AiOutputPanel = () => {
  const [activeTab, setActiveTab] = useState('Ask');

  // Placeholder outputs for each tab
  const outputs = {
    Ask: '[AI Ask output will appear here]',
    Question: '[AI Question output will appear here]',
    Summary: '[AI Summary output will appear here]',
  };

  return (
    <div className="ai-output-panel">
      <div className="ai-tabs">
        {TABS.map(tab => (
          <button
            key={tab}
            className={`ai-tab-btn${activeTab === tab ? ' active' : ''}`}
            onClick={() => setActiveTab(tab)}
          >
            {tab}
          </button>
        ))}
      </div>
      <div className="output-box">
        <p>{outputs[activeTab]}</p>
      </div>
    </div>
  );
};

export default AiOutputPanel; 