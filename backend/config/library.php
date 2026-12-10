<?php

return [
    // Send loan notifications by email as well as in-app. Requires MAIL_* settings.
    'mail_notifications' => (bool) env('LIBRARY_MAIL_NOTIFICATIONS', false),

    // Shared secret for the scheduler trigger endpoint (GitHub Actions cron on free hosting).
    'cron_token' => env('LIBRARY_CRON_TOKEN'),

    // Shown on the contact and help pages.
    'address' => env('LIBRARY_ADDRESS', 'Alamat belum diatur'),
    'hours' => env('LIBRARY_HOURS', 'Senin–Jumat 08.00–16.00'),
];
