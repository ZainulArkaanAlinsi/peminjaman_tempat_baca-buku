import { Head, usePage } from '@inertiajs/react';
import type { SharedData } from '@/types';

interface Props {
    title: string;
    description?: string;
    image?: string | null;
    noindex?: boolean;
    jsonLd?: Record<string, unknown>;
    type?: 'website' | 'book';
}

/** Title, description, canonical, Open Graph and optional JSON-LD for a page. */
export function Seo({ title, description, image, noindex, jsonLd, type = 'website' }: Props) {
    const { ziggy, name } = usePage<SharedData>().props;
    const url = ziggy.location;
    const fullTitle = `${title} · ${name}`;
    return (
        <Head>
            <title>{fullTitle}</title>
            {description && <meta name="description" content={description} />}
            <link rel="canonical" href={url} />
            {noindex && <meta name="robots" content="noindex, nofollow" />}
            <meta property="og:type" content={type} />
            <meta property="og:title" content={fullTitle} />
            {description && <meta property="og:description" content={description} />}
            <meta property="og:url" content={url} />
            <meta property="og:site_name" content={name} />
            {image && <meta property="og:image" content={image} />}
            <meta name="twitter:card" content={image ? 'summary_large_image' : 'summary'} />
            {jsonLd && <script type="application/ld+json">{JSON.stringify(jsonLd)}</script>}
        </Head>
    );
}
