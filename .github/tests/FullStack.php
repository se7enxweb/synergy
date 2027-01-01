<?php

/*
 * This file is part of the Symfony package.
 *
 * (c) Fabien Potencier <fabien@symfony.com>
 *
 * For the full copyright and license information, please view the LICENSE
 * file that was distributed with this source code.
 */

namespace Symfony\Bundle;

/**
 * Only for the tests of the whole repository (autoload-dev): they expect that all components being there doesn't enable all of them.
 * It isn't part of the package: se7enxweb/synergy 5.4 enables the installed components in applications.
 *
 * @internal
 */
final class FullStack
{
}
