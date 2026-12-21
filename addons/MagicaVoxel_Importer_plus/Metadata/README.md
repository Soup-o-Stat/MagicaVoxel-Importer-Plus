# MagicaVoxel Importer with Extensions
Imports MagicaVoxel `.vox` files as Mesh and MeshLibrary resources in Godot 4. Tested with Godot 4.8.

Enable the add-on under **Project Settings → Plugins**. After updating the add-on, reopen the project,
select any previously imported `.vox` files and click **Reimport** in the Import dock.

## Materials

Both mesh generators read palette materials from `MATL`. Greedy meshing batches diffuse colors
and preserves separate surfaces for Metal, Emit, Glass, Blend and Cloud. Missing material entries
use diffuse vertex colors. Glass and Blend use Godot's screen-space refraction. Cloud uses surface
opacity to approximate density. Volumetric scattering is not simulated.

**Emission Scale** multiplies brightness for the entire file. The default is 1 and 0 disables emission.
Power and Ldr use an approximate HDR gain of `1 + 10 × (2^Power − 1) × (1 − Ldr)`.
For fully metallic colors at maximum specular, the palette RGB values act as linear reflectance.
The original colors remain in the mesh's vertex data. Inspect the Mesh surface materials to
see their names and settings. Empty material override slots leave the imported materials active.
For a halo, enable [Glow](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html#glow)
in the scene's WorldEnvironment. The importer does not create lights or change the scene environment.

## Credits

This is an adaptation of vox-importer by JohnCWakley (https://github.com/JohnCWakley/vox-importer)
This is an adaptation of MagicaVoxelImporter by Scayze (https://github.com/scayze/MagicaVoxel-Importer)

The importer supports scaling, coordinate conversion, multiple models, groups, transforms and reference copies.
