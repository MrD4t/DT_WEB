<?php

namespace Tests\Feature;

use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\File;

class ProductImageUploadTest extends StoreTestCase
{
    private string $testSku = 'TEST-SKU-UPLOAD-99';

    protected function tearDown(): void
    {
        $dir = public_path('images/products/test-sku-upload-99');
        if (File::isDirectory($dir)) {
            File::deleteDirectory($dir);
        }

        parent::tearDown();
    }

    private function makePngUpload(string $originalName): UploadedFile
    {
        $tmpPath = tempnam(sys_get_temp_dir(), 'sku_img_');
        copy(public_path('images/logo.png'), $tmpPath);

        return new UploadedFile($tmpPath, $originalName, 'image/png', null, true);
    }

    public function test_guest_cannot_upload_images(): void
    {
        $this->postJson('/api/admin/upload-product-images', [])->assertUnauthorized();
    }

    public function test_uploads_images_into_sku_folder_and_deduplicates_filenames(): void
    {
        $this->login();
        $file1 = $this->makePngUpload('san-pham.png');
        $file2 = $this->makePngUpload('san-pham.png');

        $response = $this->post('/api/admin/upload-product-images', [
            'sku' => $this->testSku,
            'images' => [$file1, $file2],
        ]);

        $response->assertCreated()
            ->assertJson([
                'folder' => '/images/products/test-sku-upload-99',
                'urls' => [
                    '/images/products/test-sku-upload-99/san-pham.png',
                    '/images/products/test-sku-upload-99/san-pham-2.png',
                ],
            ]);

        $this->assertFileExists(public_path('images/products/test-sku-upload-99/san-pham.png'));
        $this->assertFileExists(public_path('images/products/test-sku-upload-99/san-pham-2.png'));
    }

    public function test_rejects_missing_sku(): void
    {
        $this->login();
        $file = $this->makePngUpload('demo.png');

        $response = $this->postJson('/api/admin/upload-product-images', [
            'sku' => '   ',
            'images' => [$file],
        ]);

        $response->assertUnprocessable()
            ->assertJsonValidationErrors(['sku']);
    }
}
