import { BookCard } from '@/components/library/book-card';
import { EmptyState } from '@/components/library/empty-state';
import { Pagination } from '@/components/library/pagination';
import { Seo } from '@/components/library/seo';
import { Button } from '@/components/ui/button';
import AccountLayout from '@/layouts/account-layout';
import type { Book, Paginated } from '@/types';
import { Link } from '@inertiajs/react';
import { Heart } from 'lucide-react';

export default function Favorites({ books }: { books: Paginated<Book> }) {
    return (
        <AccountLayout title="Favorit" description="Buku yang kamu simpan untuk nanti.">
            <Seo title="Favorit saya" noindex />
            {books.data.length === 0 ? (
                <EmptyState
                    icon={Heart}
                    title="Belum ada favorit"
                    description="Tekan ikon hati di halaman buku untuk menyimpannya di sini."
                    action={
                        <Button asChild className="h-11">
                            <Link href="/katalog">Jelajahi katalog</Link>
                        </Button>
                    }
                />
            ) : (
                <div className="grid grid-cols-2 gap-x-4 gap-y-8 sm:grid-cols-3 lg:grid-cols-4">
                    {books.data.map((book) => (
                        <BookCard key={book.id} book={book} />
                    ))}
                </div>
            )}
            <Pagination links={books.meta.links} className="mt-10" />
        </AccountLayout>
    );
}
