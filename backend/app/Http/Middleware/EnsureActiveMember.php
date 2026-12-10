<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Suspended accounts lose access immediately, even with a valid token or session. */
class EnsureActiveMember
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();
        if ($user && ! $user->isActive()) {
            $user->currentAccessToken()?->delete();
            abort(403, 'Akun ini dinonaktifkan. Hubungi petugas perpustakaan.');
        }

        return $next($request);
    }
}
