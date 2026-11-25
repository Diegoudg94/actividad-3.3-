<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Producto extends Model
{
    protected $table = 'productos';

    protected $fillable = ['nombre', 'descripcion', 'precio', 'cantidad'];

    protected $casts = [
        'precio' => 'decimal:2',
        'cantidad' => 'integer',
    ];
}
