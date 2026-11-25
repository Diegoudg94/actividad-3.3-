@extends('layouts.app')

@section('title', 'Detalle del producto')

@section('content')
    <h1 class="h3 mb-3">Detalle del producto</h1>
    <div class="card">
        <div class="card-body">
            <h2 class="h4 card-title">{{ $producto->nombre }}</h2>
            <p class="card-text">{{ $producto->descripcion ?: 'Sin descripción.' }}</p>
            <dl class="row mb-0">
                <dt class="col-sm-3">Precio</dt><dd class="col-sm-9">${{ number_format((float) $producto->precio, 2) }}</dd>
                <dt class="col-sm-3">Cantidad</dt><dd class="col-sm-9">{{ $producto->cantidad }}</dd>
            </dl>
        </div>
    </div>
    <div class="d-flex gap-2 mt-3">
        <a href="{{ route('productos.edit', $producto) }}" class="btn btn-warning">Editar</a>
        <a href="{{ route('productos.index') }}" class="btn btn-outline-secondary">Volver</a>
    </div>
@endsection
