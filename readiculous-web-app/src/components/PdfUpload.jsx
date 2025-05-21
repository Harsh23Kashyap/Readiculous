import React from 'react';
import './PdfUpload.css';

const PdfUpload = () => (
  <div className="pdf-upload-main">
    <div className="upload-box">
      <span role="img" aria-label="upload" style={{fontSize: '64px', opacity: 0.7}}>📄</span>
      <p className="upload-title">Drag & Drop PDF here</p>
      <p className="upload-or">or</p>
      <button className="upload-btn">Click to Open PDF</button>
    </div>
  </div>
);

export default PdfUpload; 