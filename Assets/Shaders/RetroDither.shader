// 화면 전체 후처리: 색 단계를 줄이고 4x4 Bayer 디더링으로 섞는다 (PS1 느낌)
// Full Screen Pass Renderer Feature에서 사용
Shader "BusanTaxi/RetroDither"
{
    Properties
    {
        _ColorLevels("Color Levels per Channel", Float) = 32
        _DitherStrength("Dither Strength", Range(0, 1)) = 1
    }

    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" }
        ZWrite Off
        ZTest Always
        Cull Off
        Blend Off

        Pass
        {
            Name "RetroDither"

            HLSLPROGRAM
            #pragma vertex Vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.core/Runtime/Utilities/Blit.hlsl"

            float _ColorLevels;
            float _DitherStrength;

            static const float kBayer4x4[16] =
            {
                 0,  8,  2, 10,
                12,  4, 14,  6,
                 3, 11,  1,  9,
                15,  7, 13,  5
            };

            half4 frag(Varyings i) : SV_Target
            {
                half4 c = SAMPLE_TEXTURE2D_X(_BlitTexture, sampler_PointClamp, i.texcoord);

                // 감마 공간에서 양자화해야 어두운 부분 밴딩이 고르게 나온다
                float3 g = pow(saturate(c.rgb), 1.0 / 2.2);

                uint2 p = (uint2)i.positionCS.xy % 4;
                float threshold = (kBayer4x4[p.y * 4 + p.x] + 0.5) / 16.0 - 0.5;

                float levels = max(_ColorLevels - 1.0, 1.0);
                g = floor(g * levels + 0.5 + threshold * _DitherStrength) / levels;

                c.rgb = pow(saturate(g), 2.2);
                return c;
            }
            ENDHLSL
        }
    }
}
