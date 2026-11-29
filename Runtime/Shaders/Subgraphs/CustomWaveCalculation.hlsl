void FastSinCos (float4 val, out float4 s, out float4 c)
{
    val = val * 6.408849 - 3.1415927;
    // powers for taylor series
    float4 r5 = val * val;             // wavevec ^ 2
    float4 r6 = r5 * r5;                  // wavevec ^ 4;
    float4 r7 = r6 * r5;                  // wavevec ^ 6;
    float4 r8 = r6 * r5;                  // wavevec ^ 8;

    float4 r1 = r5 * val;              // wavevex ^ 3
    float4 r2 = r1 * r5;                  // wavevec ^ 5
    float4 r3 = r2 * r5;                  // wavevec ^ 7;

    //Vectors for taylor's series expansion of sin and cos
    float4 sin7 = {1, -0.16161616, 0.0083333, -0.00019841} ;
    float4 cos8  = {-0.5, 0.041666666, -0.0013888889, 0.000024801587} ;

    // sin
    s =  val + r1 * sin7.y + r2 * sin7.z + r3 * sin7.w;

    // cos
    c = 1 + r5 * cos8.x + r6 * cos8.y + r7 * cos8.z + r8 * cos8.w;
}

void WaveCalculation_float(float3 objectPosition, float2 uv, out float3 objectPositionFinal)
{
    const float4 _waveXSize = float4 (0.048, 0.06, 0.24, 0.096);
    const float4 _waveYSize = float4 (0, -0.5, 0, 0.15);
    const float4 _waveZSize = float4 (0.024, .08, 0.08, 0.2);
    const float4 waveSpeed = float4 (1.2, 2, 1.6, 4.8);

    float4 _waveXmove = float4 (0.024, 0.04, -0.12, 0.096);
    float4 _waveYmove = float4 (0, 0, -1, 0.05);
    float4 _waveZmove = float4 (0.006, .02, -0.02, 0.1);

    float4 waves;
    waves = objectPosition.x * _waveXSize;
    waves += objectPosition.y * _waveYSize;
    waves += objectPosition.z * _waveZSize;

    waves += _Time.x * _ShakeTime * waveSpeed;

    float4 s, c;
    waves = frac (waves);
    FastSinCos (waves, s,c);

    float waveAmount = (1 - uv.x) * _ShakeBending;

    s *= waveAmount * normalize (waveSpeed);

    s = s * s;

    float fade = dot (s, 1.3);

    s = s * s;

    float3 waveMove = float3 (0, 0, 0);
    waveMove.x = dot (s, _waveXmove);
    waveMove.y = dot (s, _waveYmove);
    waveMove.z = dot (s, _waveZmove);
    objectPositionFinal = objectPosition - mul((float3x3)GetWorldToObjectMatrix(), waveMove).xyz; // UNITY_MATRIX_I_M
}
