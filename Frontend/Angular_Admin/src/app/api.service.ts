import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { Observable } from 'rxjs';

export interface BackendHealth {
  status: string;
  firebase_configured: boolean;
  firebase_message?: string;
  ai_configured: boolean;
  ai_message?: string;
}

@Injectable({ providedIn: 'root' })
export class ApiService {
  private http = inject(HttpClient);
  readonly baseUrl = 'http://127.0.0.1:8000';

  getHealth(): Observable<BackendHealth> {
    return this.http.get<BackendHealth>(`${this.baseUrl}/health`);
  }

  getAdminOverview(token: string): Observable<Record<string, unknown>> {
    const headers = new HttpHeaders({ Authorization: `Bearer ${token}` });
    return this.http.get<Record<string, unknown>>(
      `${this.baseUrl}/api/v1/admin/overview`,
      { headers },
    );
  }
}
