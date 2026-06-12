shader_type canvas_item;

// Efek kilatan buat logo biar makin kece - Wisnu
uniform float speed_kilat : hint_range(0.0, 10.0) = 1.2;
uniform float lebar_kilat : hint_range(0.0, 1.0) = 0.15;
uniform float power_kilat : hint_range(0.0, 5.0) = 1.5;
uniform float sudut_kilat : hint_range(0.0, 360.0) = 45.0;
uniform float waktu_aktif; // Sinkron sama waktu di script utama

void fragment() {
    vec4 warna_asli = texture(TEXTURE, UV);
    
    // Itung posisi kilatannya pake dot product biar miring
    float rad = radians(sudut_kilat);
    vec2 dir_vektor = vec2(cos(rad), sin(rad));
    
    float pos_skrg = dot(UV, dir_vektor);
    // Loop kilatannya biar gak berenti-berenti
    float f_waktu = mod(waktu_aktif * speed_kilat, 3.2) - 1.6;
    
    float garis = smoothstep(f_waktu - lebar_kilat, f_waktu, pos_skrg) - 
                  smoothstep(f_waktu, f_waktu + lebar_kilat, pos_skrg);
    
    garis = clamp(garis, 0.0, 1.0);
    
    // Gabungin ke warna asli, tapi cuma di bagian yang ada gambarnya (alpha)
    vec3 efek_glow = vec3(1.0, 1.0, 1.0) * garis * power_kilat * warna_asli.a;
    
    COLOR = vec4(warna_asli.rgb + efek_glow, warna_asli.a);
}
