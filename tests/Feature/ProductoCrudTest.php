<?php

namespace Tests\Feature;

use App\Models\Producto;
use Database\Seeders\ProductoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ProductoCrudTest extends TestCase
{
    use RefreshDatabase;

    public function test_las_cinco_operaciones_crud(): void
    {
        $this->get('/')->assertRedirect('/productos');
        $this->get('/productos')->assertOk()->assertSee('No hay productos registrados');
        $this->get('/productos/create')->assertOk()->assertSee('Agregar producto');

        $this->post('/productos', [
            'nombre' => 'Cuaderno',
            'descripcion' => 'De prueba',
            'precio' => '45.50',
            'cantidad' => 3,
        ])->assertRedirect('/productos');

        $producto = Producto::firstOrFail();
        $this->get('/productos')->assertOk()->assertSee('Cuaderno');
        $this->get("/productos/{$producto->id}")->assertOk()->assertSee('De prueba');
        $this->get("/productos/{$producto->id}/edit")->assertOk()->assertSee('Cuaderno');

        $this->put("/productos/{$producto->id}", [
            'nombre' => 'Cuaderno grande',
            'descripcion' => '',
            'precio' => '60.00',
            'cantidad' => 4,
        ])->assertRedirect('/productos');
        $this->assertDatabaseHas('productos', ['id' => $producto->id, 'nombre' => 'Cuaderno grande', 'cantidad' => 4]);

        $this->delete("/productos/{$producto->id}")->assertRedirect('/productos');
        $this->assertDatabaseCount('productos', 0);
    }

    public function test_rechaza_valores_invalidos(): void
    {
        $this->from('/productos/create')->post('/productos', [
            'nombre' => '',
            'precio' => '-1',
            'cantidad' => '1.5',
        ])->assertRedirect('/productos/create')->assertSessionHasErrors(['nombre', 'precio', 'cantidad']);

        $this->assertDatabaseCount('productos', 0);
    }

    public function test_el_seeder_se_puede_repetir_sin_duplicar_ni_sobrescribir_productos(): void
    {
        $this->seed(ProductoSeeder::class);
        Producto::where('nombre', 'Cuaderno')->update(['cantidad' => 7]);

        $this->seed(ProductoSeeder::class);

        $this->assertDatabaseCount('productos', 5);
        $this->assertDatabaseHas('productos', ['nombre' => 'Cuaderno', 'cantidad' => 7]);
    }
}
