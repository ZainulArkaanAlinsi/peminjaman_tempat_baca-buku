import { LucideIcon } from 'lucide-react';

export interface AuthUser {
    id: number;
    name: string;
    email: string;
    role: 'member' | 'admin';
    is_admin: boolean;
    email_verified: boolean;
}

export interface Auth {
    user: AuthUser | null;
}

/** Kept for starter-kit components (settings pages). */
export type User = AuthUser & { avatar?: string; [key: string]: unknown };

export interface BreadcrumbItem {
    title: string;
    href: string;
}

export interface NavGroup {
    title: string;
    items: NavItem[];
}

export interface NavItem {
    title: string;
    url: string;
    icon?: LucideIcon | null;
    isActive?: boolean;
}

export interface SharedData {
    name: string;
    auth: Auth;
    unreadNotifications: number;
    flash: { success: string | null; error: string | null };
    ziggy: { location: string; [key: string]: unknown };
    sidebarOpen: boolean;
    [key: string]: unknown;
}

export interface Book {
    id: number;
    slug: string;
    title: string;
    subtitle: string | null;
    author?: string;
    authors?: { name: string; slug: string }[];
    publisher?: string | null;
    isbn: string | null;
    published_year: number | null;
    pages: number | null;
    language: string;
    description?: string | null;
    excerpt: string;
    cover_url: string | null;
    category?: string | null;
    categories?: { name: string; slug: string }[];
    is_featured: boolean;
    copies_total: number | null;
    copies_available: number | null;
    is_available: boolean | null;
    rating: number | null;
    rating_count: number;
    loans_count: number;
    has_digital: boolean | null;
    is_favorite?: boolean;
}

export type LoanStatus = 'pending' | 'approved' | 'rejected' | 'borrowed' | 'overdue' | 'return_requested' | 'returned' | 'cancelled';

export interface Loan {
    id: number;
    status: LoanStatus;
    status_label: string;
    book: Book;
    member?: { id: number; name: string; email: string };
    copy_code: string | null;
    requested_at: string;
    approved_at: string | null;
    borrowed_at: string | null;
    due_at: string | null;
    return_requested_at: string | null;
    returned_at: string | null;
    cancelled_at: string | null;
    is_late: boolean;
    rejection_reason: string | null;
    member_note: string | null;
    can_cancel: boolean;
    can_request_return: boolean;
}

export interface Review {
    id: number;
    rating: number;
    body: string | null;
    author?: string;
    book?: Book;
    is_mine: boolean;
    is_hidden?: boolean;
    created_at: string;
}

export interface AppNotification {
    id: string;
    event: string;
    title: string;
    body: string;
    loan_id: number | null;
    book_slug: string | null;
    read: boolean;
    created_at: string;
}

export interface Category {
    name: string;
    slug: string;
    description?: string | null;
    books_count?: number;
}

export interface LibraryRules {
    loan_days: number;
    max_active_loans: number;
    pickup_days: number;
}

export interface PaginationLink {
    url: string | null;
    label: string;
    active: boolean;
}

/** Laravel resource collection with pagination. */
export interface Paginated<T> {
    data: T[];
    links: { first: string | null; last: string | null; prev: string | null; next: string | null };
    meta: { current_page: number; last_page: number; per_page: number; total: number; from: number | null; to: number | null; links: PaginationLink[] };
}

/** Plain Laravel paginator (->through()). */
export interface SimplePaginated<T> {
    data: T[];
    current_page: number;
    last_page: number;
    total: number;
    from: number | null;
    to: number | null;
    links: PaginationLink[];
    prev_page_url: string | null;
    next_page_url: string | null;
}
