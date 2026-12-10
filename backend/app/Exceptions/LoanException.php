<?php

namespace App\Exceptions;

use RuntimeException;

/** A business-rule failure the member or admin can act on. Rendered as 422. */
class LoanException extends RuntimeException
{
    public function __construct(string $message, public readonly string $reason = 'loan_rule')
    {
        parent::__construct($message);
    }
}
