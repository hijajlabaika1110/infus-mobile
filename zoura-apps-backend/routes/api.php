<?php

use App\Http\Controllers\UserController;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::post('/login', [UserController::class, 'login']);

// Route::middleware('auth:sanctum')->post('/users', [UserController::class, 'store']);
// Route::middleware('auth:sanctum')->get('/users', [UserController::class, 'index']);