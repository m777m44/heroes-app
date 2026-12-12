{activeTab === 'preview' ? (
  <AndroidXmlVisualPreview
    path={activeFile.path}
    content={activeFile.content}
    onOpenCode={() => setActiveTab('code')} // يبقى activeFile كما هو
  />
) : (
  <CodeEditor file={activeFile} onChange={/* ... */} />
)}