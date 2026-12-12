export class TaskFlowSDK {
  constructor(private baseUrl = 'http://localhost:3000/api', private apiKey?: string) {}
  private headers() { const h: any = { 'Content-Type': 'application/json' }; if (this.apiKey) h['X-API-Key'] = this.apiKey; return h; }
  async getTasks(query: any = {}) { const qs = new URLSearchParams(query).toString(); const res = await fetch(`${this.baseUrl}/tasks?${qs}`, { headers: this.headers() }); return res.json(); }
  async createTask(data: any) { const res = await fetch(`${this.baseUrl}/tasks`, { method: 'POST', headers: this.headers(), body: JSON.stringify(data) }); return res.json(); }
}