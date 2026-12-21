<?php

declare(strict_types=1);

namespace App\Utils;

use InvalidArgumentException;
use PDO;

final class DatabaseFactory
{
    /**
     * @param array<string,string> $config
     */
    public static function create(array $config): PDO
    {
        $driver = strtolower($config['driver'] ?? 'sqlite');

        switch ($driver) {
            case 'sqlite':
                $path = $config['path']
                    ?? dirname(__DIR__, 2) . DIRECTORY_SEPARATOR . 'database.sqlite';
                $dsn = 'sqlite:' . $path;
                break;

            case 'pgsql':
                $host = $config['host'] ?? '127.0.0.1';
                $port = $config['port'] ?? '5432';
                if ($port === '') {
                    $port = '5432';
                }
                $name = $config['name'] ?? '';
                $dsn = "pgsql:host={$host};port={$port};dbname={$name}";
                break;

            case 'mysql':
                $host = $config['host'] ?? '127.0.0.1';
                $port = $config['port'] ?? '3306';
                if ($port === '') {
                    $port = '3306';
                }
                $name = $config['name'] ?? '';
                $dsn = "mysql:host={$host};port={$port};dbname={$name};charset=utf8mb4";
                break;

            default:
                throw new InvalidArgumentException('Pilote de base non pris en charge.');
        }

        $user = $config['user'] ?? null;
        $password = $config['password'] ?? null;

        return new PDO($dsn, $user, $password, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]);
    }
}
