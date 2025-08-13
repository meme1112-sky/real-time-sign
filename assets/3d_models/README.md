# 3D Avatar Models

This directory contains 3D avatar models in GLB format for the Flutter 3D Avatar system.

## Required Models

To use the 3D avatar system, you need to add the following GLB model files:

1. **human_avatar.glb** - Realistic human avatar
2. **bird_avatar.glb** - Flying bird avatar  
3. **robot_avatar.glb** - Futuristic robot avatar
4. **animal_avatar.glb** - Cute animal avatar
5. **fantasy_avatar.glb** - Magical fantasy character

## How to Add Models

1. **Download free 3D models** from:
   - [Sketchfab](https://sketchfab.com/3d-models?features=downloadable&sort_by=-likeCount&type=models)
   - [TurboSquid](https://www.turbosquid.com/Search/3D-Models/free)
   - [Free3D](https://free3d.com/)

2. **Convert to GLB format** if needed:
   - Use [Blender](https://www.blender.org/) (free)
   - Use online converters like [Online-Convert](https://www.online-convert.com/)

3. **Place models in this directory** with the exact filenames listed above

## Model Requirements

- **Format**: GLB (GL Binary)
- **Polygon count**: Under 10,000 for mobile performance
- **Textures**: Include all textures and materials
- **Animations**: Idle/breathing animations preferred
- **Size**: Keep under 5MB per model

## Alternative: Use Placeholder Models

If you don't have 3D models yet, you can:
1. Use the 2D avatar system temporarily
2. Download free sample models from the sources above
3. Create simple models in Blender

## Testing

After adding models, run:
```bash
flutter clean
flutter pub get
flutter run
```

The avatar selector should now show all available 3D models! 