const updateTask = async (id: string, patch: any) => {
  await queryClient.cancelQueries({ queryKey: ['tasks'] });
  const previous = queryClient.getQueryData<any[]>(['tasks']);
  queryClient.setQueryData(['tasks'], (old: any[]) => old.map(t => t.id === id ? { ...t, ...patch } : t));
  try { await api.patch(`/tasks/${id}`, patch); }
  catch (err) { queryClient.setQueryData(['tasks'], previous); throw err; }
};