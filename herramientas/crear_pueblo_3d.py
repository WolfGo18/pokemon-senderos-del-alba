"""Run with Blender --background --python herramientas/crear_pueblo_3d.py.
Original editable models; world coordinates are (east, height, south).
"""
import bpy, math, random
from pathlib import Path
from mathutils import Vector

OUT = Path(__file__).resolve().parents[1] / 'recursos' / 'modelos_3d'
OUT.mkdir(parents=True, exist_ok=True)
(OUT / 'fuentes').mkdir(exist_ok=True)
(OUT / 'fuentes' / '.gdignore').touch()
random.seed(18)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

def mat(name, color):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    bsdf = next((n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    if bsdf is None:
        bsdf = m.node_tree.nodes.new('ShaderNodeBsdfPrincipled')
        output = m.node_tree.nodes.new('ShaderNodeOutputMaterial')
        m.node_tree.links.new(bsdf.outputs['BSDF'], output.inputs['Surface'])
    bsdf.inputs['Base Color'].default_value = (*color, 1)
    bsdf.inputs['Roughness'].default_value = .78
    return m

M = {n: mat(n,c) for n,c in {
    'pradera':(.35,.65,.27), 'borde':(.26,.43,.23), 'camino':(.86,.73,.49),
    'marfil':(.95,.88,.70), 'blanco':(.97,.97,.89), 'teja':(.68,.20,.13),
    'teja_clara':(.86,.32,.19), 'madera':(.34,.19,.11), 'tronco':(.40,.25,.13),
    'hoja':(.17,.45,.24), 'hoja_clara':(.29,.60,.28), 'hoja_luz':(.47,.70,.30),
    'cristal':(.27,.67,.76), 'azul':(.20,.36,.57), 'piedra':(.62,.67,.61),
    'rosa':(.95,.47,.55), 'amarillo':(1,.81,.24), 'agua':(.21,.63,.76),
    'piel':(.87,.62,.43), 'rojo':(.85,.16,.16), 'pantalon':(.13,.22,.34),
    'negro':(.06,.09,.12), 'luz':(1,.91,.52), 'mochila':(.78,.53,.21)
}.items()}

def pos(p): return (p[0], -p[2], p[1])
def finish(obj,name,p,material):
    obj.name=name
    obj.location=pos(p)
    obj.data.materials.append(M[material])
    return obj
def box(name,p,size,material,bevel=.06):
    bpy.ops.mesh.primitive_cube_add()
    ob=finish(bpy.context.object,name,p,material)
    ob.scale=(size[0]/2,size[2]/2,size[1]/2)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bevel:
        mod=ob.modifiers.new('Bordes suaves','BEVEL'); mod.width=bevel; mod.segments=2
        ob.modifiers.new('Normales','WEIGHTED_NORMAL')
    return ob
def ball(name,p,size,material):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=8)
    ob=finish(bpy.context.object,name,p,material)
    ob.scale=(size[0],size[2],size[1])
    for poly in ob.data.polygons: poly.use_smooth=True
    return ob
def cylinder(name,p,radius,height,material):
    bpy.ops.mesh.primitive_cylinder_add(vertices=12,radius=radius,depth=height)
    return finish(bpy.context.object,name,p,material)
def roof(x,z,w,d,h,material):
    # Triangular gabled roof with true volume and overhang.
    pts=[(-w/2,-d/2,0),(w/2,-d/2,0),(0,-d/2,h),
         (-w/2,d/2,0),(w/2,d/2,0),(0,d/2,h)]
    mesh=bpy.data.meshes.new('Tejado')
    mesh.from_pydata([(x+a,-(z+b),3.05+c) for a,b,c in pts],[],
                    [(0,2,1),(3,4,5),(0,3,5,2),(2,5,4,1),(0,1,4,3)])
    mesh.update()
    ob=bpy.data.objects.new('Tejado',mesh); bpy.context.collection.objects.link(ob)
    ob.data.materials.append(M[material])
    # Slim transverse tile lines break up the large roof planes.
    slope=math.atan2(h,w/2)
    for side in [-1,1]:
        for i in range(1,6):
            t=i/6
            ob=box('Hilera de tejas',(x+side*w/2*t,3.08+h*(1-t),z),(.08,.07,d+.04),'teja_clara',.015)
            ob.rotation_euler[1]=side*slope

def house(x,z,lab=False):
    w=5.4 if lab else 4.5; d=3.6
    box('Cimientos',(x,.18,z),(w+.3,.36,d+.3),'piedra')
    box('Paredes',(x,1.65,z),(w,2.9,d),'marfil')
    box('Cornisa',(x,2.95,z),(w+.2,.18,d+.2),'blanco')
    roof(x,z,w+.65,d+.65,1.65,'azul' if lab else 'teja')
    box('Chimenea',(x+w*.28,4,z-.7),(.5,1.5,.55),'marfil')
    front=z+d/2
    box('Marco puerta',(x,1.1,front+.09),(1.18,2.2,.16),'blanco')
    box('Puerta',(x,1.05,front+.19),(.94,2,.12),'azul' if lab else 'madera')
    ball('Pomo',(x+.31,1,front+.29),(.06,.06,.06),'amarillo')
    for side in [-1,1]:
        wx=x+side*w*.31
        box('Marco ventana',(wx,1.85,front+.08),(1.12,1.13,.15),'blanco')
        box('Cristal',(wx,1.85,front+.18),(.92,.92,.1),'cristal')
        box('Parteluz',(wx,1.85,front+.25),(.07,.95,.06),'blanco')
        box('Parteluz',(wx,1.85,front+.25),(.95,.07,.06),'blanco')
        box('Jardinera',(wx,1.18,front+.22),(1.2,.25,.45),'madera')
        for off in [-.35,0,.35]: ball('Flores ventana',(wx+off,1.4,front+.25),(.16,.16,.16),'rosa')
    for i in range(2): box('Escalon',(x,.08+i*.08,front+.55-i*.25),(1.7,.16,.7),'piedra')
    box('Sendero entrada',(x,.025,(front+2)/2),(1.65,.05,2-front),'camino')

box('Isla de Pueblo Alba',(0,-.48,0),(29,.9,23),'borde',.7)
box('Cesped',(0,-.06,0),(28.8,.18,22.8),'pradera',.5)
box('Camino principal',(0,.035,2),(27,.07,2.6),'camino',.3)
box('Camino de llegada',(0,.04,6.5),(2.8,.08,10),'camino',.3)
cylinder('Plazoleta',(0,.045,2),3.1,.09,'camino')
house(-6,-3.8)
house(5.7,-4.4,True)

def tree(x,z,s=1):
    cylinder('Tronco',(x,.85*s,z),.24*s,1.7*s,'tronco')
    ball('Copa',(x,2.25*s,z),(1.15*s,1.35*s,1.1*s),'hoja')
    ball('Copa iluminada',(x-.28*s,2.9*s,z-.12*s),(.9*s,1*s,.9*s),'hoja_clara')
    ball('Brotes',(x+.25*s,3.35*s,z),(.65*s,.7*s,.65*s),'hoja_luz')
for x,z,s in [(-12,-8,1.2),(-9,-9,1),(-3,-9,1.2),(1,-9,1),(10,-8,1.2),(12,-5,1),
              (-12,-3,1),(-12,5,1.1),(-10,9,1),(-6,9,1.1),(5,9,1),(11,9,1.2),(12,4.8,1)]: tree(x,z,s)

# Pond and stones, flowers and hedges are original meshes, not extracted game assets.
ball('Orilla',(7.5,.01,5.8),(2.7,.12,1.7),'piedra')
ball('Estanque',(7.5,.10,5.8),(2.43,.06,1.43),'agua')
for x,z in [(6.6,5.7),(8.1,6.3)]:
    cylinder('Nenufar',(x,.18,z),.25,.025,'hoja_clara')
    ball('Flor de agua',(x,.24,z),(.09,.08,.09),'rosa')
for i in range(38):
    x=random.uniform(-12,12); z=random.choice([random.uniform(-8,-7),random.uniform(4.3,8)])
    if abs(x)<2 or (x>4 and z>4): continue
    cylinder('Tallo',(x,.17,z),.025,.3,'hoja')
    ball('Flor',(x,.34,z),(.10,.08,.1),random.choice(['rosa','amarillo','blanco']))
for x in [-10,-8.9,-7.8,3.2,4.3,5.4]: ball('Arbusto',(x,.48,8.1),(.68,.55,.55),'hoja_clara')
for x in list(range(-13,-2,2))+list(range(3,14,2)):
    box('Poste cerca',(x,.52,10.1),(.16,1.05,.16),'blanco')
    box('Travesano',(x+.85,.65,10.1),(1.8,.14,.12),'blanco')
    box('Travesano',(x+.85,.30,10.1),(1.8,.12,.12),'blanco')
for x,z in [(-3,1),(3,1),(-10,2.2),(10,2.2)]:
    cylinder('Farola',(x,1.25,z),.07,2.5,'azul')
    box('Lampara',(x,2.5,z),(.35,.48,.35),'luz')
    box('Sombrero farola',(x,2.78,z),(.5,.09,.5),'azul')
box('Poste cartel',(-2.8,.55,4.8),(.13,1.1,.13),'madera')
box('Cartel',(-2.8,1.05,4.8),(1.35,.65,.12),'madera')
for x in [-7.9,-5.1]:
    box('Pata banco',(x,.32,5),(.12,.6,.6),'azul')
box('Asiento banco',(-6.5,.64,5),(3.2,.14,.65),'madera')
box('Respaldo banco',(-6.5,1.05,4.73),(3.2,.64,.13),'madera')

def export(name):
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+'.glb')),export_format='GLB',use_selection=True,export_apply=True)

export('pueblo_alba')
# Blender workspace camera and lighting are not exported into the playable scene.
bpy.ops.object.camera_add(location=(21,-29,26))
cam=bpy.context.object
cam.rotation_euler=(Vector((0,0,0))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO'; cam.data.ortho_scale=35; bpy.context.scene.camera=cam
bpy.ops.object.light_add(type='SUN',location=(0,0,12))
bpy.context.object.rotation_euler=(.5,-.4,-.5); bpy.context.object.data.energy=2
bpy.context.scene.world.color=(.55,.7,.85)
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'fuentes'/'pueblo_alba.blend'))

bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
# Trainer with separate pivot nodes for real-time walk animation in Godot.
box('Torso',(0,1.10,0),(.48,.58,.29),'rojo',.12)
box('Camiseta',(0,1.33,.03),(.32,.09,.30),'blanco',.03)
ball('Cabeza',(0,1.63,0),(.27,.29,.25),'piel')
ball('Pelo',(0,1.76,-.06),(.28,.20,.23),'madera')
ball('Gorra',(0,1.85,0),(.30,.13,.28),'rojo')
box('Visera',(0,1.78,.25),(.46,.05,.28),'blanco',.04)
for x in [-.09,.09]:
    ball('Ojo',(x,1.65,.23),(.033,.045,.025),'negro')
box('Mochila',(0,1.12,-.23),(.36,.42,.2),'mochila',.08)
for side,name in [(-1,'Izquierda'),(1,'Derecha')]:
    for limb,height,length,width,material in [('Pierna',.82,.63,.18,'pantalon'),('Brazo',1.35,.50,.15,'piel')]:
        x=side*(.14 if limb=='Pierna' else .33)
        pivot=bpy.data.objects.new(limb+name,None); bpy.context.collection.objects.link(pivot); pivot.location=pos((x,height,0))
        bpy.context.view_layer.update()
        ob=box(limb+'Malla',(x,height-length/2,0),(width,length,width),material,.065)
        ob.parent=pivot; ob.matrix_parent_inverse=pivot.matrix_world.inverted()
        if limb=='Pierna':
            shoe=box('Zapato',(x,.13,.06),(.22,.18,.35),'negro',.06)
            shoe.parent=pivot; shoe.matrix_parent_inverse=pivot.matrix_world.inverted()
export('entrenador')
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'fuentes'/'entrenador.blend'))
print('MODELOS_ALBA_OK')
