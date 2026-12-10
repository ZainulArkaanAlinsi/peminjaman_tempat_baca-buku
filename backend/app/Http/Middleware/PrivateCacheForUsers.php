<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Personalised pages must never land in shared or service-worker caches. */
class PrivateCacheForUsers
{
    public function handle(Request $request, Closure $next): Response
    {
        $response = $next($request);
        if ($request->user()) {
            $response->headers->set('Cache-Control', 'private, no-store');
        }

        return $response;
    }
}
