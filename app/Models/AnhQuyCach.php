<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Storage;

class AnhQuyCach extends Model
{
    protected $table = 'anh_quy_cach';

    protected $primaryKey = 'ma_anh';

    public $timestamps = false;

    protected $fillable = ['duong_dan_anh'];

    protected $appends = ['url'];

    public function getUrlAttribute(): string
    {
        return Storage::disk('public')->url(implode('/', array_map('rawurlencode', explode('/', $this->duong_dan_anh))));
    }
}
