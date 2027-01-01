#include <metal_stdlib>
using namespace metal;

constexpr sampler linearClamp(filter::linear, address::clamp_to_edge);

// The structures here mirror the Swift types of the same names.
struct Vertex { float4 position; float4 normal; };
struct Instance { float4x4 model; float4 color; float4 options; };
struct PointLight { float4 position; float4 color; };
struct Sprite { float4 position; float4 velocity; float4 color; };
struct Uniforms {
    float4x4 viewProjection;
    float4x4 inverseViewProjection;
    float4 cameraPosition;
    float4 cameraRight;
    float4 cameraUp;
    float4 skyTop;
    float4 skyHorizon;
    float4 moonDirection;
    float4 moonColor;
    float4 ambient;
    // Time, light count, output width, output height.
    float4 options;
    // Water line, the screen height that lands on it, and the squash.
    float4 mirror;
    // A shaft of light, if its color is not black.
    float4 spotPosition;
    float4 spotDirection;
    float4 spotColor;
};

struct ScreenOut { float4 position [[position]]; float2 uv; };

vertex ScreenOut screenVertex(uint id [[vertex_id]]) {
    float2 uv = float2((id << 1) & 2, id & 2);
    ScreenOut out;
    out.position = float4(uv * float2(2, -2) + float2(-1, 1), 0, 1);
    out.uv = uv;
    return out;
}

static float hash(float3 p) {
    return fract(sin(dot(p, float3(12.9898, 78.233, 37.719))) * 43758.5453);
}

// Smooth random values between 0 and 1.
static float noise(float2 p) {
    float2 cell = floor(p);
    float2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash(float3(cell, 0.0));
    float b = hash(float3(cell + float2(1, 0), 0.0));
    float c = hash(float3(cell + float2(0, 1), 0.0));
    float d = hash(float3(cell + float2(1, 1), 0.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Layers of noise, each turned, sized, and drifting differently, so no pattern repeats.
static float waveHeight(float2 p, float time) {
    const float2x2 turn = float2x2(float2(0.80, 0.60), float2(-0.60, 0.80));
    const float2 drifts[4] = { {0.25, 0.55}, {-0.6, 0.3}, {0.5, -0.45}, {-0.35, -0.8} };
    // Patches of rougher and calmer water.
    float gust = 0.5 + noise(p * 0.045 + time * 0.04);
    float2 q = p * float2(0.16, 0.3);
    float height = 0.0;
    float size = 0.42;
    for (int i = 0; i < 4; i++) {
        height += noise(q + drifts[i] * time) * size;
        q = turn * q * 2.13 + 17.3;
        size *= 0.47;
    }
    return height * gust;
}

static float3 skyColor(float3 direction, constant Uniforms &u) {
    float height = saturate(direction.y);
    float3 color = mix(u.skyHorizon.rgb, u.skyTop.rgb, pow(height, 0.45));
    float moon = dot(direction, u.moonDirection.xyz);
    // skyTop.a is 0 on nights with no moon or stars.
    color += u.skyTop.a * u.moonColor.rgb * (smoothstep(0.99945, 0.99965, moon) * 1.3
                                + pow(saturate(moon), 500.0) * 0.18);
    return color;
}

fragment float4 skyFragment(ScreenOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
    float2 ndc = in.uv * float2(2, -2) + float2(-1, 1);
    float4 far = u.inverseViewProjection * float4(ndc, 1, 1);
    float3 direction = normalize(far.xyz / far.w - u.cameraPosition.xyz);
    float3 color = skyColor(direction, u);

    // Stars, fixed to directions in the sky.
    float3 cell = floor(direction * 320.0);
    float seed = hash(cell);
    if (u.skyTop.a > 0.0 && seed > 0.9975 && direction.y > 0.03) {
        float twinkle = 0.6 + 0.4 * sin(u.options.x * 2.0 + seed * 4000.0);
        float3 offset = fract(direction * 320.0) - 0.5;
        color += twinkle * saturate(1.0 - length(offset) * 1.8) * saturate(direction.y * 5.0);
    }
    return float4(color, 1);
}

struct MeshOut {
    float4 position [[position]];
    float3 world;
    float3 normal;
    float3 color;
    float material;
    float seed;
    // Height within the shape before it was placed.
    float rise;
};

vertex MeshOut meshVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                          constant Vertex *vertices [[buffer(0)]],
                          constant Instance *instances [[buffer(1)]],
                          constant Uniforms &u [[buffer(2)]]) {
    Instance instance = instances[iid];
    float4 world = instance.model * vertices[vid].position;
    // Dividing by the squared column lengths undoes uneven scaling of normals.
    float3x3 m = float3x3(instance.model[0].xyz, instance.model[1].xyz, instance.model[2].xyz);
    float3 n = vertices[vid].normal.xyz;
    n /= float3(length_squared(m[0]), length_squared(m[1]), length_squared(m[2]));

    MeshOut out;
    out.position = u.viewProjection * world;
    out.world = world.xyz;
    out.normal = m * n;
    out.color = instance.color.rgb;
    out.material = instance.options.x;
    out.seed = hash(instance.model[3].xyz);
    out.rise = vertices[vid].position.y;
    return out;
}

fragment float4 meshFragment(MeshOut in [[stage_in]],
                             constant Uniforms &u [[buffer(0)]],
                             constant PointLight *lights [[buffer(1)]],
                             texture2d<float> reflection [[texture(0)]],
                             texture2d<float> words [[texture(1)]]) {
    float time = u.options.x;
    int material = int(in.material + 0.5);
    if (material == 2) { return float4(in.color * 1.7, 1); }
    if (material == 3) {
        float pulse = 0.5 + 0.5 * sin(time * 2.5 + in.seed * 40.0);
        return float4(in.color * (0.4 + 2.6 * pulse), 1);
    }

    float3 normal = normalize(in.normal);
    float3 view = normalize(u.cameraPosition.xyz - in.world);
    bool water = material == 1;
    if (water) {
        float2 p = in.world.xz;
        float here = waveHeight(p, time);
        // Calm the ripples far away, where they would shimmer.
        float calm = 1.0 / (1.0 + length(in.world - u.cameraPosition.xyz) / 60.0);
        float2 slope = float2(waveHeight(p + float2(0.15, 0), time) - here,
                              waveHeight(p + float2(0, 0.15), time) - here) / 0.15;
        normal = normalize(float3(-slope.x * calm, 1, -slope.y * calm));
    }

    // Polished metal: little color of its own, mostly what it mirrors.
    if (material == 4) {
        float3 reflected = reflect(-view, normal);
        float rim = pow(1.0 - saturate(dot(view, normal)), 3.0);
        // A bright band above and a dim floor below give the curves their gleam.
        float band = smoothstep(0.0, 0.25, reflected.y) * (1.0 - smoothstep(0.35, 0.9, reflected.y));
        float3 color = in.color * (0.12 + 0.75 * band + 0.25 * saturate(reflected.y))
            + skyColor(reflected, u) * (0.6 + rim);
        for (int i = 0; i < int(u.options.y); i++) {
            float3 toLight = lights[i].position.xyz - in.world;
            float distance = length(toLight);
            float3 direction = toLight / max(distance, 0.001);
            float ratio = distance / lights[i].position.w;
            float falloff = 1.0 / (1.0 + ratio * ratio);
            float facing = saturate(dot(reflected, direction));
            color += lights[i].color.rgb * falloff
                * (in.color * (pow(facing, 6.0) * 1.6 + 0.35 * saturate(dot(normal, direction)))
                   + pow(facing, 90.0) * 4.0 + rim * 0.8);
        }
        return float4(color, 1);
    }

    float moon = saturate(dot(normal, u.moonDirection.xyz));
    float3 light = u.ambient.rgb * (0.7 + 0.3 * normal.y) + u.moonColor.rgb * moon * 0.3;
    float3 color = in.color * light;
    float3 shine = 0;
    for (int i = 0; i < int(u.options.y); i++) {
        float3 toLight = lights[i].position.xyz - in.world;
        float distance = length(toLight);
        float3 direction = toLight / max(distance, 0.001);
        float ratio = distance / lights[i].position.w;
        float falloff = 1.0 / (1.0 + ratio * ratio);
        color += in.color * lights[i].color.rgb * saturate(dot(normal, direction)) * falloff * 1.4;
        if (water) {
            shine += lights[i].color.rgb
                * pow(saturate(dot(reflect(-view, normal), direction)), 180.0) * falloff * 5.0;
        }
    }
    // What the shaft of light falls on. Even the darkest walls catch a little of it.
    float3 fromSpot = in.world - u.spotPosition.xyz;
    float away = length(fromSpot);
    float3 along = fromSpot / max(away, 0.001);
    float within = smoothstep(0.975, 0.998, dot(along, u.spotDirection.xyz));
    float reach = away / 80.0;
    color += (in.color + 0.025) * u.spotColor.rgb * within * saturate(dot(normal, -along))
        * 4.5 / (1.0 + reach * reach);
    if (water) {
        float3 reflected = reflect(-view, normal);
        float fresnel = 0.15 + 0.85 * pow(1.0 - saturate(dot(view, normal)), 4.0);
        color += skyColor(reflected, u) * fresnel + shine;

        // The fireworks' mirror image, broken up by the waves and drawn out downward.
        float2 uv = in.position.xy / u.options.zw + normal.xz * float2(0.22, 0.4);
        float3 mirrored = 0;
        for (int i = -3; i <= 3; i++) {
            float2 smear = float2(0, float(i) * 0.007);
            mirrored += reflection.sample(linearClamp, uv + smear).rgb * (4.0 - abs(float(i)));
        }
        color += mirrored / 16.0 * 0.4;

        // The message ripples gently, so its letters hold together.
        float2 wordUV = in.position.xy / u.options.zw + normal.xz * float2(0.045, 0.11);
        float3 message = words.sample(linearClamp, wordUV).rgb * 2.0
            + words.sample(linearClamp, wordUV + float2(0, 0.004)).rgb
            + words.sample(linearClamp, wordUV - float2(0, 0.004)).rgb;
        color += message / 4.0 * 0.25;
    }

    // Fade the far distance into the horizon.
    float haze = smoothstep(70.0, 210.0, length(in.world - u.cameraPosition.xyz));
    return float4(mix(color, u.skyHorizon.rgb, haze), 1);
}

// A shaft of light: faint, brighter toward its source, with bands sliding upward.
fragment float4 beamFragment(MeshOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
    // Marked as twinkling: a shape already dimmed to the strength wanted.
    if (int(in.material + 0.5) == 3) { return float4(in.color, 0); }
    // Marked as glowing: a lighthouse's beam. It thins to nothing at its edges and toward
    // its far end, like light in haze.
    if (int(in.material + 0.5) == 2) {
        float3 toViewer = normalize(u.cameraPosition.xyz - in.world);
        float middle = pow(abs(dot(normalize(in.normal), toViewer)), 3.0);
        return float4(in.color * (0.075 * middle * pow(saturate(in.rise), 1.5)), 0);
    }
    float rising = 0.75 + 0.25 * sin(in.world.y * 2.2 - u.options.x * 9.0);
    float strength = (0.1 + 0.012 * in.world.y) * rising;
    return float4(in.color * strength, 0);
}

// A ghost: faint where seen face on, a little firmer around its edges. The dark hollows
// of its face are more solid, so that they still read.
fragment float4 spectreFragment(MeshOut in [[stage_in]], constant Uniforms &u [[buffer(0)]]) {
    float3 toViewer = normalize(u.cameraPosition.xyz - in.world);
    float edge = 1.0 - abs(dot(normalize(in.normal), toViewer));
    bool hollow = max(in.color.r, max(in.color.g, in.color.b)) < 0.05;
    float alpha = hollow ? 0.6 : 0.07 + 0.2 * edge;
    return float4(in.color * alpha, alpha);
}

struct SpriteOut { float4 position [[position]]; float2 offset; float4 color; };

static SpriteOut placeSprite(Sprite s, uint vid, constant Uniforms &u) {
    const float2 corners[6] = { {-1,-1}, {1,-1}, {1,1}, {-1,-1}, {1,1}, {-1,1} };
    float2 corner = corners[vid];
    float radius = s.position.w;

    // Stretch along the direction of travel as seen on screen.
    float2 motion = float2(dot(s.velocity.xyz, u.cameraRight.xyz),
                           dot(s.velocity.xyz, u.cameraUp.xyz));
    float speed = length(motion);
    float2 along = speed > 0.01 ? motion / speed : float2(1, 0);
    float2 across = float2(-along.y, along.x);
    float stretch = radius + speed * 0.022;
    float2 offset = along * corner.x * stretch + across * corner.y * radius;
    float3 world = s.position.xyz + u.cameraRight.xyz * offset.x + u.cameraUp.xyz * offset.y;

    SpriteOut out;
    out.position = u.viewProjection * float4(world, 1);
    out.offset = corner;
    out.color = s.color;
    return out;
}

vertex SpriteOut spriteVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                              constant Sprite *sprites [[buffer(0)]],
                              constant Uniforms &u [[buffer(1)]]) {
    return placeSprite(sprites[iid], vid, u);
}

vertex SpriteOut reflectionVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                                  constant Sprite *sprites [[buffer(0)]],
                                  constant Uniforms &u [[buffer(1)]]) {
    Sprite s = sprites[iid];
    // A true mirror image of a high burst would fall below the screen, so it is squashed
    // toward the far shore.
    s.position.y *= -0.35;
    s.velocity.y *= -0.35;
    s.position.w *= 1.4;
    return placeSprite(s, vid, u);
}

// The words are flipped on screen about the water line, so that they land on visible water
// at a size that can still be made out. A true mirror image would be below the screen.
vertex SpriteOut wordReflectionVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                                      constant Sprite *sprites [[buffer(0)]],
                                      constant Uniforms &u [[buffer(1)]]) {
    SpriteOut out = placeSprite(sprites[iid], vid, u);
    float height = out.position.y / out.position.w;
    out.position.y = (u.mirror.x - (height - u.mirror.y) * u.mirror.z) * out.position.w;
    return out;
}

fragment float4 spriteFragment(SpriteOut in [[stage_in]]) {
    float d = length(in.offset);
    float alpha = smoothstep(1.0, 0.2, d);
    // Premultiplied: opacity 0 adds light, opacity 1 covers what is behind.
    return float4(in.color.rgb * alpha, in.color.a * alpha);
}

static float3 blur(texture2d<float> source, float2 uv) {
    float2 texel = 1.0 / float2(source.get_width(), source.get_height());
    float3 sum = source.sample(linearClamp, uv).rgb * 4.0;
    sum += source.sample(linearClamp, uv + texel * float2(-1, -1)).rgb;
    sum += source.sample(linearClamp, uv + texel * float2(1, -1)).rgb;
    sum += source.sample(linearClamp, uv + texel * float2(-1, 1)).rgb;
    sum += source.sample(linearClamp, uv + texel * float2(1, 1)).rgb;
    return sum / 8.0;
}

fragment float4 brightFragment(ScreenOut in [[stage_in]], texture2d<float> source [[texture(0)]]) {
    float3 color = blur(source, in.uv);
    float brightness = max(color.r, max(color.g, color.b));
    return float4(color * saturate((brightness - 0.6) / max(brightness, 0.001)), 1);
}

fragment float4 blurFragment(ScreenOut in [[stage_in]], texture2d<float> source [[texture(0)]]) {
    return float4(blur(source, in.uv), 1);
}

fragment float4 compositeFragment(ScreenOut in [[stage_in]],
                                  texture2d<float> scene [[texture(0)]],
                                  texture2d<float> bloom [[texture(1)]]) {
    float3 c = scene.sample(linearClamp, in.uv).rgb + bloom.sample(linearClamp, in.uv).rgb * 0.55;
    // ACES filmic curve, then gamma.
    c = saturate((c * (2.51 * c + 0.03)) / (c * (2.43 * c + 0.59) + 0.14));
    return float4(pow(c, float3(1.0 / 2.2)), 1);
}
