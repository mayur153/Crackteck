<?php

/**
 * Test script for Hybrid SDUI implementation
 * Run this script to test the backend API endpoints
 */

require_once __DIR__ . '/vendor/autoload.php';

use Illuminate\Foundation\Application;
use Illuminate\Http\Request;

// Simple test function to check API endpoints
function testEndpoint($url, $method = 'GET', $data = null) {
    echo "\n🧪 Testing: $method $url\n";
    echo str_repeat('-', 50) . "\n";
    
    $ch = curl_init();
    curl_setopt($ch, CURLOPT_URL, $url);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, 10);
    curl_setopt($ch, CURLOPT_HTTPHEADER, [
        'Content-Type: application/json',
        'Accept: application/json'
    ]);
    
    if ($method === 'POST') {
        curl_setopt($ch, CURLOPT_POST, true);
        if ($data) {
            curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($data));
        }
    }
    
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $error = curl_error($ch);
    curl_close($ch);
    
    if ($error) {
        echo "❌ CURL Error: $error\n";
        return false;
    }
    
    echo "📊 HTTP Status: $httpCode\n";
    
    if ($httpCode >= 200 && $httpCode < 300) {
        echo "✅ Success!\n";
        $decoded = json_decode($response, true);
        if ($decoded) {
            echo "📄 Response:\n";
            echo json_encode($decoded, JSON_PRETTY_PRINT) . "\n";
        } else {
            echo "📄 Raw Response: $response\n";
        }
        return true;
    } else {
        echo "❌ Failed!\n";
        echo "📄 Response: $response\n";
        return false;
    }
}

echo "🚀 CrackTech Hybrid SDUI Backend Test\n";
echo "====================================\n";

$baseUrl = 'http://localhost:8000/api';

// Test basic connectivity
echo "\n1. Testing API Connectivity\n";
testEndpoint("$baseUrl/test");

// Test health check
echo "\n2. Testing Health Check\n";
testEndpoint("$baseUrl/health");

// Test UI schema endpoints
echo "\n3. Testing UI Schema Endpoints\n";
testEndpoint("$baseUrl/ui/role_selection");

// Test signup schema endpoints
echo "\n4. Testing Signup Schema Endpoints\n";
testEndpoint("$baseUrl/schemas/signup/field_executive");
testEndpoint("$baseUrl/schemas/signup/delivery_man");
testEndpoint("$baseUrl/schemas/signup/sales_person");

// Test auth schema
echo "\n5. Testing Auth Schema\n";
testEndpoint("$baseUrl/schemas/auth");

// Test cache clear
echo "\n6. Testing Cache Clear\n";
testEndpoint("$baseUrl/schemas/cache/clear", 'POST');

echo "\n🏁 Test Complete!\n";
echo "================\n";

echo "\n📋 Next Steps:\n";
echo "1. Run 'php artisan migrate --seed' to set up database\n";
echo "2. Start Laravel server: 'php artisan serve'\n";
echo "3. Test Flutter app with hybrid role selection: '/hybrid_role_selection'\n";
echo "4. Check logs for HYBRID_UI and HYBRID_ACTION messages\n";

echo "\n🔧 Debugging Commands:\n";
echo "- Clear cache: curl -X POST $baseUrl/schemas/cache/clear\n";
echo "- Test role selection: curl $baseUrl/ui/role_selection\n";
echo "- Check logs: tail -f storage/logs/laravel.log\n";

echo "\n📱 Flutter Testing:\n";
echo "1. Navigate to '/hybrid_role_selection' in the app\n";
echo "2. Tap on any role to test hybrid action handling\n";
echo "3. Check console for HYBRID_* debug messages\n";
echo "4. Compare with native '/role_select_native' screen\n";

echo "\n🎯 Success Criteria:\n";
echo "✅ All API endpoints return 200 status\n";
echo "✅ Role selection screen loads from backend JSON\n";
echo "✅ Role buttons trigger hybrid actions correctly\n";
echo "✅ Navigation works with roleId parameter passing\n";
echo "✅ Fallback schema works when backend is unavailable\n";
echo "✅ Comprehensive logging shows hybrid operations\n";

?>
