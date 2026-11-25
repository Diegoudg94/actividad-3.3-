@extends('layouts.app')

@section('title', 'Editar producto')

@section('content')
    <h1 class="h3 mb-3">Editar producto</h1>
    <form action="{{ route('productos.update', $producto) }}" method="POST" class="bg-white border rounded p-4">
        @csrf
        @method('PUT')
        @include('productos.form')
    </form>
@endsection
