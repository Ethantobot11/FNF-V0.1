#pragma header
uniform float targetColorR;
uniform float targetColorG;
uniform float targetColorB;

void main()
{
    vec4 color = flixel_texture2D(bitmap, openfl_TextureCoordv);

    // Green-dominant pixel = the fill we want to recolor
    bool isGreen = (color.g > color.r + 0.05) && (color.g > color.b + 0.05) && (color.g > 0.2);

    if (isGreen)
    {
        // Same math as the HScript: keep the green's own brightness, swap hue
        float intensity = color.g;
        gl_FragColor = vec4(targetColorR * intensity,
                            targetColorG * intensity,
                            targetColorB * intensity,
                            color.a);
    }
    else
    {
        gl_FragColor = color;
    }
}