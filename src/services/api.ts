
import {
  DashboardStats,
  FailureType,
  GmaoAsset,
  GmaoUser,
  InterventionReport,
  MaintenanceRequest,
  PlatformLog,
  SparePart,
  Station,
  UrgencyLevel,
  WorkPermit,
} from '../types/gmao';

export const API_BASE_URL = (
  (import.meta.env.VITE_API_URL as string | undefined) ||
  'http://localhost/naftal-gmao/backend/api'
).replace(/\/+$/, '');

// ======================================================
// AUTH TOKEN
// ======================================================

const TOKEN_KEY = 'naftal_gmao_token';

let authToken: string | null =
  typeof window !== 'undefined'
    ? localStorage.getItem(TOKEN_KEY) ||
      sessionStorage.getItem(TOKEN_KEY)
    : null;

export function setAuthToken(
  token: string | null,
  remember = false
): void {
  authToken = token;

  if (typeof window === 'undefined') return;

  if (token === null) {
    localStorage.removeItem(TOKEN_KEY);
    sessionStorage.removeItem(TOKEN_KEY);
    return;
  }

  if (remember) {
    localStorage.setItem(TOKEN_KEY, token);
    sessionStorage.removeItem(TOKEN_KEY);
  } else {
    sessionStorage.setItem(TOKEN_KEY, token);
    localStorage.removeItem(TOKEN_KEY);
  }
}

export function getAuthToken(): string | null {
  return authToken;
}

// ======================================================
// API ERROR
// ======================================================

export class ApiError extends Error {
  status: number;

  constructor(message: string, status: number) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
  }
}

// ======================================================
// REQUEST
// ======================================================

async function request<T>(
  path: string,
  options: RequestInit = {}
): Promise<T> {
  const headers: Record<string, string> = {
    Accept: 'application/json',
    'Content-Type': 'application/json',
    'X-Requested-With': 'XMLHttpRequest',
    ...(options.headers as Record<string, string> | undefined),
  };

  if (authToken) {
    headers.Authorization = `Bearer ${authToken}`;
  }

  let response: Response;

  try {
    response = await fetch(`${API_BASE_URL}${path}`, {
      ...options,
      headers,
    });
  } catch {
    throw new ApiError(
      `Impossible de joindre le backend PHP (${API_BASE_URL}). Vérifiez qu'Apache et MySQL sont démarrés dans XAMPP.`,
      0
    );
  }

  let data: Record<string, unknown>;

  try {
    data = (await response.json()) as Record<string, unknown>;
  } catch {
    throw new ApiError(
      'Réponse invalide du serveur PHP. Vérifiez les erreurs PHP et le format JSON.',
      response.status
    );
  }

  if (!response.ok || data.success === false) {
    const message =
      typeof data.error === 'string'
        ? data.error
        : typeof data.message === 'string'
          ? data.message
          : `Erreur serveur (${response.status}).`;

    throw new ApiError(message, response.status);
  }

  return data as T;
}

// ======================================================
// TYPES
// ======================================================

export interface AuthStatusResponse {
  success: true;
  databaseConnected: boolean;
  needsSetup: boolean;
  authenticated: boolean;
  user: GmaoUser | null;
}

export interface LoginResponse {
  success: true;
  token: string;
  expiresInHours?: number;
  user: GmaoUser;
}

export interface CreateUserPayload {
  name: string;
  email: string;
  role: string;
  roleLabel: string;
  password: string;
  matricule?: string;
  stationCode?: string;
  specialty?: string;
  serviceMaintenanceId?: number;
  phone?: string;
  active?: boolean;
}

export interface UpdateUserPayload {
  name?: string;
  matricule?: string;
  email?: string;
  stationCode?: string;
  specialty?: string;
  serviceMaintenanceId?: number;
  phone?: string;
  active?: boolean;
  password?: string;
}

export interface UsersResponse {
  success: true;
  users: GmaoUser[];
  roles?: {
    id: number;
    code: string;
    libelle: string;
    description?: string | null;
  }[];
}

export interface StationsResponse {
  success: true;
  stations: (
    Station & {
      id: number;
      district: string;
      active: number;
      total: number;
    }
  )[];
  services: {
    id: number;
    nom: string;
    description: string | null;
  }[];
}

// ======================================================
// API
// ======================================================

export const gmaoApi = {
  // AUTHENTIFICATION

  checkAuthStatus: () =>
    request<AuthStatusResponse>('/auth/status.php'),

  setupFirstAdmin: (payload: {
    name: string;
    email: string;
    matricule: string;
    password: string;
  }) =>
    request<LoginResponse>('/auth/setup.php', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  login: (
    identifier: string,
    password: string,
    remember: boolean
  ) =>
    request<LoginResponse>('/auth/login.php', {
      method: 'POST',
      body: JSON.stringify({
        identifier,
        password,
        remember,
      }),
    }),

  logout: () =>
    request<{ success: true }>('/auth/logout.php', {
      method: 'POST',
    }),

  // UTILISATEURS

  fetchUsers: () =>
    request<UsersResponse>('/users/index.php'),

  createUser: (payload: CreateUserPayload) =>
    request<{ success: true; user: GmaoUser }>(
      '/users/index.php',
      {
        method: 'POST',
        body: JSON.stringify({
          name: payload.name,
          email: payload.email,
          role: payload.role,
          roleLabel: payload.roleLabel,
          password: payload.password,
          matricule: payload.matricule,
          stationCode: payload.stationCode,
          specialty: payload.specialty,
          serviceMaintenanceId: payload.serviceMaintenanceId,
          phone: payload.phone,
          active: payload.active,
        }),
      }
    ),

  updateUser: (
    userId: string,
    updates: Partial<UpdateUserPayload>
  ) =>
    request<{ success: true; user: GmaoUser }>(
      '/users/index.php',
      {
        method: 'PUT',
        body: JSON.stringify({
          id: Number(userId),
          ...updates,
        }),
      }
    ),

  toggleUserActive: (id: string, active: boolean) =>
    request<{ success: true; user: GmaoUser }>(
      '/users/index.php',
      {
        method: 'PUT',
        body: JSON.stringify({
          id: Number(id),
          active,
        }),
      }
    ),

  deleteUser: (id: string) =>
    request<{ success: true }>(
      `/users/index.php?id=${encodeURIComponent(id)}`,
      {
        method: 'DELETE',
      }
    ),

  // STATIONS ET SERVICES

  fetchStations: () =>
    request<StationsResponse>('/stations/index.php'),

  // BIENS

  fetchAssets: (stationCode?: string) => {
    const query = stationCode
      ? `?station_code=${encodeURIComponent(stationCode)}`
      : '';

    return request<{
      success: true;
      assets: GmaoAsset[];
    }>(`/biens/index.php${query}`);
  },

  createAsset: (payload: {
    name: string;
    code: string;
    zone: string;
    category?: string;
    stationCode?: string;
  }) =>
    request<{ success: true; asset: GmaoAsset }>(
      '/biens/index.php',
      {
        method: 'POST',
        body: JSON.stringify(payload),
      }
    ),

  updateAsset: (
    id: string,
    updates: Partial<
      Pick<GmaoAsset, 'name' | 'zone' | 'status'>
    >
  ) =>
    request<{ success: true; asset: GmaoAsset }>(
      '/biens/index.php',
      {
        method: 'PUT',
        body: JSON.stringify({
          id: Number(id),
          ...updates,
        }),
      }
    ),

  // TYPES DE PANNES

  fetchFailureTypes: () =>
    request<{
      success: true;
      failureTypes: FailureType[];
    }>('/pannes/index.php'),

  // DEMANDES D'INTERVENTION

  fetchRequests: (stationCode?: string) => {
    const query = stationCode
      ? `?station_code=${encodeURIComponent(stationCode)}`
      : '';

    return request<{
      success: true;
      requests: MaintenanceRequest[];
    }>(`/demandes/index.php${query}`);
  },

  createRequest: (payload: {
    stationId?: number | null;
    stationCode?: string;
    failureType: string;
    failureTypeId?: number;
    panneAutre?: string;
    urgency: UrgencyLevel;
    description: string;
    safetyShutdown: boolean;
  }) =>
    request<{
      success: true;
      request: MaintenanceRequest;
    }>('/demandes/index.php', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  updateRequestAction: (payload: {
    id: string;
    action:
      | 'validate_district'
      | 'refuse_district'
      | 'transmit_tech'
      | 'reject_tech'
      | 'close_centre';
    reason?: string;
    service?: string;
  }) =>
    request<{
      success: true;
      request: MaintenanceRequest;
    }>('/demandes/index.php', {
      method: 'PUT',
      body: JSON.stringify(payload),
    }),

  // INTERVENTIONS

  planIntervention: (payload: {
    requestId: string;
    diagnosis: string;
    parts: string;
    technicianIds: number[];
  }) =>
    request<{
      success: true;
      request: MaintenanceRequest;
    }>('/interventions/index.php', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  updateInterventionProgress: (payload: {
    requestId: string;
    progressLabel: string;
    startDate: string;
    endDate: string;
    workDone: string;
  }) =>
    request<{
      success: true;
      request: MaintenanceRequest;
    }>('/interventions/index.php', {
      method: 'PUT',
      body: JSON.stringify(payload),
    }),

  // RAPPORTS

  submitInterventionReport: (payload: {
    requestId: string;
    startDate: string;
    endDate: string;
    workDone: string;
  }) =>
    request<{
      success: true;
      reportCode: string;
      request: MaintenanceRequest;
    }>('/rapports/index.php', {
      method: 'POST',
      body: JSON.stringify(payload),
    }),

  fetchInterventionReport: (requestRef: string) =>
    request<{
      success: true;
      report: InterventionReport;
    }>(
      `/rapports/index.php?request_id=${encodeURIComponent(requestRef)}`
    ),

  // PERMIS DE TRAVAIL

  fetchPermits: () =>
    request<{
      success: true;
      permits: WorkPermit[];
    }>('/permis/index.php'),

  togglePermitChecklist: (
    id: string,
    toggleItemId: string
  ) =>
    request<{
      success: true;
      permit: WorkPermit;
    }>('/permis/index.php', {
      method: 'PUT',
      body: JSON.stringify({
        id,
        toggleItemId,
      }),
    }),

  decidePermit: (
    id: string,
    decision: 'valide' | 'refuse',
    observations: string
  ) =>
    request<{
      success: true;
      permit: WorkPermit;
    }>('/permis/index.php', {
      method: 'PUT',
      body: JSON.stringify({
        id,
        decision,
        observations,
      }),
    }),

  // PIECES DE RECHANGE

  fetchSpareParts: () =>
    request<{
      success: true;
      spareParts: SparePart[];
    }>('/pieces/index.php'),

  // HISTORIQUES

  fetchLogs: (limit = 40, requestId?: string) =>
    request<{
      success: true;
      logs: PlatformLog[];
    }>(
      `/historiques/index.php?limit=${limit}${
        requestId ? `&demande_id=${encodeURIComponent(requestId)}` : ''
      }`
    ),

  // DASHBOARD

  fetchDashboardStats: () =>
    request<{
      success: true;
      stats: DashboardStats;
    }>('/dashboard/index.php'),
};
