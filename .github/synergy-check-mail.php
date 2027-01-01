<?php

/*
 * Builds an address and an email and sends the email through the null transport,
 * in an application that requires only se7enxweb/synergy. Symfony\Component\Mime\Address
 * checks every address with egulias/email-validator, so the package has to arrive
 * with Synergy itself.
 * Usage: php .github/synergy-check-mail.php <app-dir>
 */

use Symfony\Component\Mailer\Mailer;
use Symfony\Component\Mailer\Transport;
use Symfony\Component\Mime\Address;
use Symfony\Component\Mime\Email;
use Symfony\Component\Mime\Exception\RfcComplianceException;

if (!isset($argv[1]) || !is_file($argv[1].'/vendor/autoload.php')) {
    fwrite(\STDERR, "Usage: php .github/synergy-check-mail.php <app-dir>\n");
    exit(2);
}
require $argv[1].'/vendor/autoload.php';

$email = (new Email())
    ->from(new Address('sender@example.com', 'Sender'))
    ->to(new Address('receiver@example.com'))
    ->subject('Synergy')
    ->text('Text');
(new Mailer(Transport::fromDsn('null://null')))->send($email);

if (false === strpos($email->toString(), 'receiver@example.com')) {
    echo "FAIL: the email does not hold its receiver\n";
    exit(1);
}

try {
    new Address('not an address');
    echo "FAIL: an invalid address was accepted\n";
    exit(1);
} catch (RfcComplianceException $e) {
}
echo "PASS: an address and an email are built and the email is sent through the null transport\n";
