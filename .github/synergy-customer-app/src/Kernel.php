<?php

namespace App;

use Symfony\Bundle\FrameworkBundle\FrameworkBundle;
use Symfony\Bundle\FrameworkBundle\Kernel\MicroKernelTrait;
use Symfony\Component\DependencyInjection\Loader\Configurator\ContainerConfigurator;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Kernel as BaseKernel;
use Symfony\Component\Mailer\MailerInterface;
use Symfony\Component\Mime\Email;
use Symfony\Component\Routing\Loader\Configurator\RoutingConfigurator;

class Kernel extends BaseKernel
{
    use MicroKernelTrait;

    public function registerBundles(): iterable
    {
        yield new FrameworkBundle();
    }

    public function getProjectDir(): string
    {
        return \dirname(__DIR__);
    }

    public function hello(): Response
    {
        return new Response('hello from '.BaseKernel::VERSION);
    }

    public function mail(MailerInterface $mailer): Response
    {
        $mailer->send((new Email())->from('shop@example.com')->to('customer@example.com')->subject('Order')->text('Thank you'));

        return new Response('mail sent');
    }

    protected function configureContainer(ContainerConfigurator $container): void
    {
        $container->extension('framework', [
            'secret' => 'not-a-secret',
            'mailer' => ['dsn' => 'sendmail://default?command='.str_replace('%', '%%', rawurlencode($this->getProjectDir().'/bin/sendmail -t'))],
        ]);
    }

    protected function configureRoutes(RoutingConfigurator $routes): void
    {
        $routes->add('hello', '/hello')->controller([self::class, 'hello']);
        $routes->add('mail', '/mail')->controller([self::class, 'mail']);
    }
}
