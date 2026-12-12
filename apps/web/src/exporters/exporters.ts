export const exportTasks = (tasks: any[], format: 'csv' | 'json' | 'pdf') => {
  if (format === 'json') { const blob = new Blob([JSON.stringify(tasks, null, 2)], { type: 'application/json' }); const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = 'tasks.json'; a.click(); }
  if (format === 'csv') { const rows = [['id','title','status','priority'], ...tasks.map(t => [t.id, t.title, t.status, t.priority])]; const csv = rows.map(r => r.join(',')).join('\n'); const blob = new Blob([csv], { type: 'text/csv' }); ... }
  if (format === 'pdf') { import('jspdf').then(({ jsPDF }) => { const d = new jsPDF(); tasks.forEach(t => d.text(`${t.title} — ${t.status}`)); d.save('tasks.pdf'); }); }
};