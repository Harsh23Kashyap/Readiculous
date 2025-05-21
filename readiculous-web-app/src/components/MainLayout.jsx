import React, { useState } from 'react';
import Sidebar from './Sidebar';
import PdfUpload from './PdfUpload';
import PdfViewer from './PdfViewer';
import AiOutputPanel from './AiOutputPanel';
import './MainLayout.css';

const MainLayout = () => {
  const [screen, setScreen] = useState('upload');

  // For demo, switch to viewer on upload click
  const handleOpen = () => setScreen('viewer');

  return (
    <div className="main-layout-3col">
      <Sidebar />
      <main className="main-content">
        {screen === 'upload' ? (
          <>
            <PdfUpload />
            <button style={{marginTop: 32}} onClick={handleOpen}>Simulate Open PDF</button>
          </>
        ) : (
          <PdfViewer />
        )}
      </main>
      {screen === 'viewer' && (
        <aside className="right-panel">
          <AiOutputPanel />
        </aside>
      )}
    </div>
  );
};

export default MainLayout; 