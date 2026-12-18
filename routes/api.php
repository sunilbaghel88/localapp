<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\AppBrandingController;
use App\Http\Controllers\Api\HomeController;
use App\Http\Controllers\Api\ProductController;
use App\Http\Controllers\Api\CartController;
use App\Http\Controllers\Api\CheckoutController;
use App\Http\Controllers\Api\OrderController;
use App\Http\Controllers\Api\AddressController;
use App\Http\Controllers\Api\UserTypeController;
use App\Http\Controllers\Api\Shop\ShopMetaController;
use App\Http\Controllers\Api\Shop\ShopOwnerPeopleController;
use App\Http\Controllers\Api\Shop\ShopBulkSmsController;
use App\Http\Controllers\Api\Shop\ShopOwnerShopController;
use App\Http\Controllers\Api\Shop\ShopProductController;
use App\Http\Controllers\Api\Shop\ShopProductImageController;
use App\Http\Controllers\Api\Shop\ShopPurchaseInvoiceController;
use App\Http\Controllers\Api\Shop\ShopOrderController;
use App\Http\Controllers\Api\Shop\ShopOrderCreateController;
use App\Http\Controllers\Api\Shop\ShopRewardRedemptionController;
use App\Http\Controllers\Api\Shop\ShopUserTypeAssignmentController;
use App\Http\Controllers\Api\Shop\ShopOfflineBillController;
use App\Http\Controllers\Api\Shop\ShopMeetingController;
use App\Http\Controllers\Api\Shop\ShopSupplierController;
use App\Http\Controllers\Api\Partner\PartnerApiController;

// Public routes
Route::post('/login', [AuthController::class, 'login'])->name('api.login');
Route::post('/login/otp/request', [AuthController::class, 'requestEmailOtp'])->name('api.login.otp.request');
Route::post('/login/otp/verify', [AuthController::class, 'loginWithOtp'])->name('api.login.otp.verify');
Route::post('/login/sms/otp/request', [AuthController::class, 'requestSmsOtp'])->name('api.login.sms.otp.request');
Route::post('/login/sms/otp/verify', [AuthController::class, 'loginWithSmsOtp'])->name('api.login.sms.otp.verify');
Route::post('/register/sms/otp/verify', [AuthController::class, 'registerWithSmsOtp'])->name('api.register.sms.otp.verify');
Route::post('/register', [AuthController::class, 'register'])->name('api.register');

Route::get('/app-branding', [AppBrandingController::class, 'show'])->name('api.app-branding.show');
Route::get('/home', [HomeController::class, 'index'])->name('api.home');
Route::get('/products', [ProductController::class, 'index'])->name('api.products.index');
Route::get('/products/{product:slug}', [ProductController::class, 'show'])->name('api.products.show');

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/user', function (Request $request) {
        $user = $request->user();

        return $user ? $user->toAuthArray() : [];
    });
    Route::patch('/user', [AuthController::class, 'updateProfile'])->name('api.user.update');
    Route::patch('/user/password', [AuthController::class, 'updatePassword'])->name('api.user.password');
    Route::post('/logout', [AuthController::class, 'logout'])->name('api.logout');
    Route::get('/user-types', [UserTypeController::class, 'index'])->name('api.user-types.index');

    // Cart
    Route::get('/cart', [CartController::class, 'index'])->name('api.cart.index');
    Route::post('/cart/add', [CartController::class, 'add'])->name('api.cart.add');
    Route::patch('/cart/update/{cartItem}', [CartController::class, 'update'])->name('api.cart.update');
    Route::delete('/cart/remove/{cartItem}', [CartController::class, 'remove'])->name('api.cart.remove');

    // Checkout
    Route::get('/checkout', [CheckoutController::class, 'index'])->name('api.checkout.index');
    Route::post('/checkout/address', [CheckoutController::class, 'storeAddress'])->name('api.checkout.address');
    Route::post('/checkout', [CheckoutController::class, 'store'])->name('api.checkout.store');

    // Orders
    Route::get('/orders', [OrderController::class, 'index'])->name('api.orders.index');
    Route::get('/orders/{order}', [OrderController::class, 'show'])->name('api.orders.show');

    // Shop owner management APIs
    Route::prefix('shop')->group(function () {
        // Metadata
        Route::get('/shops', [ShopMetaController::class, 'shops']);
        Route::get('/shop-types', [ShopMetaController::class, 'shopTypes']);
        Route::get('/states', [ShopMetaController::class, 'states']);
        Route::post('/shops', [ShopOwnerShopController::class, 'store']);
        Route::get('/shops/{shop}', [ShopOwnerShopController::class, 'show']);
        Route::patch('/shops/{shop}', [ShopOwnerShopController::class, 'update']);
        Route::post('/shops/{shop}/documents', [ShopOwnerShopController::class, 'uploadDocument']);
        Route::get('/shops/{shop}/partners', [ShopOwnerShopController::class, 'partners']);
        Route::get('/shops/{shop}/partners/search', [ShopOwnerShopController::class, 'searchPartners']);
        Route::post('/shops/{shop}/partners', [ShopOwnerShopController::class, 'attachPartner']);
        Route::delete('/shops/{shop}/partners/{user}', [ShopOwnerShopController::class, 'detachPartner']);
        Route::get('/categories', [ShopMetaController::class, 'categories']);
        Route::get('/brands', [ShopMetaController::class, 'brands']);

        // Products
        Route::get('/products', [ShopProductController::class, 'index']);
        Route::post('/products/hindi-name', [ShopProductController::class, 'hindiName']);
        Route::post('/products', [ShopProductController::class, 'store']);
        Route::get('/products/{product}', [ShopProductController::class, 'show']);
        Route::patch('/products/{product}', [ShopProductController::class, 'update']);
        Route::post('/product-images/upload', [ShopProductImageController::class, 'store']);
        Route::post('/product-images/generate', [ShopProductImageController::class, 'generate']);
        Route::get('/purchase-invoices', [ShopPurchaseInvoiceController::class, 'index']);
        Route::get('/purchase-invoices/{purchaseInvoice}', [ShopPurchaseInvoiceController::class, 'show']);
        Route::patch('/purchase-invoices/{purchaseInvoice}', [ShopPurchaseInvoiceController::class, 'update']);
        Route::post('/purchase-invoices/extract', [ShopPurchaseInvoiceController::class, 'extract']);
        Route::post('/purchase-invoices/bulk-create', [ShopPurchaseInvoiceController::class, 'bulkCreate']);

        Route::get('/suppliers', [ShopSupplierController::class, 'index']);
        Route::post('/suppliers', [ShopSupplierController::class, 'store']);
        Route::get('/suppliers/{supplier}', [ShopSupplierController::class, 'show']);
        Route::patch('/suppliers/{supplier}', [ShopSupplierController::class, 'update']);
        Route::post('/suppliers/{supplier}/apply-margin', [ShopSupplierController::class, 'applyMargin']);

        // Orders (create-on-behalf-of-customer)
        Route::get('/order-create/search-customers', [ShopOrderCreateController::class, 'searchCustomers']);
        Route::get('/order-create/partners', [ShopOrderCreateController::class, 'listPartners']);
        Route::get('/order-create/delivery-agents', [ShopOrderCreateController::class, 'listDeliveryAgents']);
        Route::get('/order-create/search-products', [ShopOrderCreateController::class, 'searchProducts']);
        Route::get('/order-create/customers/{customerId}/addresses', [ShopOrderCreateController::class, 'customerAddresses']);
        Route::post('/order-create/customers', [ShopOrderCreateController::class, 'storeCustomer']);
        Route::post('/order-create/partners', [ShopOrderCreateController::class, 'storePartner']);
        Route::post('/order-create/delivery-agents', [ShopOrderCreateController::class, 'storeDeliveryAgent']);
        Route::post('/order-create/customers/{customerId}/addresses', [ShopOrderCreateController::class, 'storeCustomerAddress']);
        Route::post('/order-create/ai-suggest', [ShopOrderCreateController::class, 'aiSuggest']);
        Route::post('/orders', [ShopOrderCreateController::class, 'store']);

        Route::get('/orders', [ShopOrderController::class, 'index']);
        Route::get('/orders/{order}', [ShopOrderController::class, 'show']);
        Route::patch('/orders/{order}', [ShopOrderController::class, 'update']);
        Route::post('/orders/{order}/grant-reward', [ShopOrderController::class, 'grantReward']);

        Route::get('/reward-redemptions', [ShopRewardRedemptionController::class, 'index']);
        Route::post('/reward-redemptions/{rewardRedemptionRequest}/approve', [ShopRewardRedemptionController::class, 'approve']);
        Route::post('/reward-redemptions/{rewardRedemptionRequest}/reject', [ShopRewardRedemptionController::class, 'reject']);

        Route::get('/assignable-users', [ShopUserTypeAssignmentController::class, 'users']);
        Route::put('/users/{user}/user-types', [ShopUserTypeAssignmentController::class, 'update']);
        Route::get('/people/meta', [ShopOwnerPeopleController::class, 'meta']);
        Route::get('/people', [ShopOwnerPeopleController::class, 'index']);
        Route::post('/people/customers', [ShopOwnerPeopleController::class, 'storeCustomer']);
        Route::post('/people/partners', [ShopOwnerPeopleController::class, 'storePartner']);
        Route::post('/people/bulk-sms', [ShopBulkSmsController::class, 'store']);
        Route::get('/sms-templates', [ShopBulkSmsController::class, 'templates']);
        Route::get('/bulk-sms', [ShopBulkSmsController::class, 'index']);
        Route::get('/bulk-sms/{batch}', [ShopBulkSmsController::class, 'show']);
        Route::get('/people/{user}', [ShopOwnerPeopleController::class, 'show']);
        Route::patch('/people/{user}', [ShopOwnerPeopleController::class, 'update']);

        Route::get('/offline-bills', [ShopOfflineBillController::class, 'index']);
        Route::post('/offline-bills', [ShopOfflineBillController::class, 'store']);
        Route::get('/offline-bills/dues', [ShopOfflineBillController::class, 'dues']);
        Route::post('/offline-bills/dues/remind', [ShopOfflineBillController::class, 'remindDues']);
        Route::get('/offline-bills/{offlineBill}', [ShopOfflineBillController::class, 'show']);
        Route::patch('/offline-bills/{offlineBill}', [ShopOfflineBillController::class, 'update']);

        Route::get('/meetings', [ShopMeetingController::class, 'index']);
        Route::post('/meetings', [ShopMeetingController::class, 'store']);
        Route::get('/meetings/{meeting}', [ShopMeetingController::class, 'show']);
        Route::post('/meetings/{meeting}/photos', [ShopMeetingController::class, 'storePhotos']);
        Route::delete('/meetings/{meeting}/photos/{photo}', [ShopMeetingController::class, 'destroyPhoto']);
    });

    // Partner (Sanctum + reward-eligible user types / shop-type mapping)
    Route::prefix('partner')->middleware('partner')->group(function () {
        Route::get('/shops', [PartnerApiController::class, 'shops']);
        Route::get('/reward-grants', [PartnerApiController::class, 'rewardGrants']);
        Route::get('/reward-grants/{grant}', [PartnerApiController::class, 'showRewardGrant']);
        Route::get('/reward-redemptions', [PartnerApiController::class, 'rewardRedemptions']);
        Route::post('/reward-redemptions', [PartnerApiController::class, 'createRewardRedemption']);
        Route::get('/meetings', [PartnerApiController::class, 'meetings']);
        Route::get('/meetings/{meeting}', [PartnerApiController::class, 'showMeeting']);
        Route::get('/order-create/search-customers', [PartnerApiController::class, 'searchCustomers']);
        Route::get('/order-create/search-products', [PartnerApiController::class, 'searchProducts']);
        Route::get('/order-create/customers/{customerId}/addresses', [PartnerApiController::class, 'customerAddresses']);
        Route::post('/order-create/ai-suggest', [PartnerApiController::class, 'aiSuggest']);
        Route::post('/orders', [PartnerApiController::class, 'store']);
    });

    // Addresses
    Route::get('/addresses', [AddressController::class, 'index'])->name('api.addresses.index');
    Route::post('/addresses', [AddressController::class, 'store'])->name('api.addresses.store');
    Route::patch('/addresses/{address}', [AddressController::class, 'update'])->name('api.addresses.update');
    Route::delete('/addresses/{address}', [AddressController::class, 'destroy'])->name('api.addresses.destroy');
    Route::post('/addresses/{address}/set-default', [AddressController::class, 'setDefault'])->name('api.addresses.set-default');
});
