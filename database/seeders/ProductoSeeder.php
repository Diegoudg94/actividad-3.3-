<?php

namespace Database\Seeders;

use App\Models\Producto;
use Illuminate\Database\Seeder;

class ProductoSeeder extends Seeder
{
    public function run(): void
    {
        foreach ([
            ['nombre' => 'Cuaderno', 'descripcion' => 'Cuaderno de 100 hojas', 'precio' => 45.50, 'cantidad' => 20],
            ['nombre' => 'Lápiz', 'descripcion' => 'Lápiz de grafito HB', 'precio' => 8.00, 'cantidad' => 50],
            ['nombre' => 'Borrador', 'descripcion' => 'Borrador blanco', 'precio' => 12.00, 'cantidad' => 35],
            ['nombre' => 'Regla', 'descripcion' => 'Regla de plástico de 30 cm', 'precio' => 18.90, 'cantidad' => 15],
            ['nombre' => 'Carpeta', 'descripcion' => 'Carpeta tamaño carta', 'precio' => 32.00, 'cantidad' => 25],
        ] as $datos) {
            Producto::firstOrCreate(
                ['nombre' => $datos['nombre']],
                $datos,
            );
        }
    }
}
