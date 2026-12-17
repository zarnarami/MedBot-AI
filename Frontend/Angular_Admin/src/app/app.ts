import { Component, OnInit, inject, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ApiService, BackendHealth } from './api.service';

type AdminModule =
  | 'overview'
  | 'users'
  | 'doctors'
  | 'verification'
  | 'appointments'
  | 'categories'
  | 'ai_monitor'
  | 'notifications'
  | 'settings'
  | 'profile';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './app.html',
  styleUrl: './app.scss',
})
export class App implements OnInit {
  private api = inject(ApiService);

  isLoggedIn = signal(false);
  firebaseToken = '';
  loginError = signal('');
  activeModule = signal<AdminModule>('overview');
  searchQuery = '';
  loading = signal(false);
  backendHealth = signal<BackendHealth | null>(null);
  backendError = signal('');

  readonly modules: { id: AdminModule; label: string }[] = [
    { id: 'overview', label: 'Dashboard Overview' },
    { id: 'users', label: 'User Management' },
    { id: 'doctors', label: 'Doctor Management' },
    { id: 'verification', label: 'Doctor Verification' },
    { id: 'appointments', label: 'Appointment Management' },
    { id: 'categories', label: 'Medical Categories' },
    { id: 'ai_monitor', label: 'AI Service Monitoring' },
    { id: 'notifications', label: 'Notification Management' },
    { id: 'settings', label: 'Application Settings' },
    { id: 'profile', label: 'Admin Profile' },
  ];

  ngOnInit(): void {
    this.checkBackend();
  }

  checkBackend(): void {
    this.loading.set(true);
    this.backendError.set('');
    this.api.getHealth().subscribe({
      next: (res) => {
        this.backendHealth.set(res);
        this.loading.set(false);
      },
      error: () => {
        this.backendError.set(
          'Backend unreachable at http://127.0.0.1:8000. Start FastAPI with Uvicorn.',
        );
        this.loading.set(false);
      },
    });
  }

  login(): void {
    if (!this.firebaseToken.trim()) {
      this.loginError.set('Enter a valid Firebase Admin ID Token.');
      return;
    }
    this.loginError.set('');
    this.isLoggedIn.set(true);
  }

  logout(): void {
    this.firebaseToken = '';
    this.isLoggedIn.set(false);
  }
}
