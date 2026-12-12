export default function Tasks() {
  const [items, setItems] = useState<any[]>([]);
  const [query, setQuery] = useState({ search: '', status: '', priority: '', page: 1, limit: 10 });
  const [sort, setSort] = useState('createdAt');
  const load = async () => {
    const params = new URLSearchParams({ page: String(query.page), limit: String(query.limit), sort, ...Object.fromEntries(Object.entries(query).filter(([, v]) => v && v !== '1')) });
    const res = await fetch(`/api/tasks?${params}`);
    setItems(await res.json());
  };
  useEffect(() => { load(); }, [query, sort]);
  return (
    <div>
      <input placeholder="بحث…" value={query.search} onChange={e => setQuery({ ...query, search: e.target.value })} />
      <select value={query.status} onChange={e => setQuery({ ...query, status: e.target.value })}><option>الكل</option>...</select>
      <select value={sort} onChange={e => setSort(e.target.value)}>...</select>
      {items.map(t => <div key={t.id}>{t.title}</div>)}
    </div>
  );
}