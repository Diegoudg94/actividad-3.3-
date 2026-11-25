@extends('layouts.app')

@section('title', 'Agregar producto')

@section('content')
    <h1 class="h3 mb-3">Agregar producto</h1>
    <form action="{{ route('productos.store') }}" method="POST" class="bg-white border rounded p-4">
        @csrf
        @include('productos.form')
    </form>
@endsection
