import bpy as b,sys,os
from mathutils import Vector,Quaternion
from math import radians,sin,pi
s=b.context.scene
rig=next(o for o in s.objects if o.type=='ARMATURE')
mouth=b.data.objects['Beak']
s.frame_set(1)
rig.animation_data_clear();mouth.data.shape_keys.animation_data_clear()
s.render.resolution_x=s.render.resolution_y=256;s.render.resolution_percentage=100;s.render.film_transparent=True
s.render.use_persistent_data=True;s.cycles.samples=6;s.cycles.max_bounces=2
s.camera.data.ortho_scale=5.8
b.data.objects['Plane'].hide_render=True
def axis(v,ang):return Quaternion(v,radians(ang))
def turn(name,q):
 a=rig.pose.bones[name];R=a.bone.matrix_local.to_quaternion()
 a.rotation_mode='QUATERNION';a.rotation_quaternion=R.inverted()@q@R
X=(1,0,0);Y=(0,1,0);Z=(0,0,1)
def pose(name,arm=-13,tip=-13,yaw=0,bend=0,nod=0,roll=0,blink=0,look=0,pout=0,horn=0,step=0,lift=0):
 for a in rig.pose.bones:a.matrix_basis.identity()
 turn('Body',axis(X,bend)@axis(Y,roll))
 turn('Head',axis(Z,yaw)@axis(X,nod)@axis(Y,-roll*.5))
 for d,k in [(1,'.L'),(-1,'.R')]:
  turn('Gaze'+k,axis(Z,d*23)@axis(X,look))
  n=axis(Z,d*33)@Vector((0,sin(radians(63-153*blink)),__import__('math').cos(radians(63-153*blink))))
  turn('Lid'+k,Vector((0,-1,0)).rotation_difference(n))
  turn('Wing'+k,axis(Y,-d*arm)@axis(X,-bend*.35))
  turn('Tip'+k,axis(Y,-d*tip))
  turn('Leg'+k,axis(X,-bend-d*step*26)@axis(Y,-roll))
  turn('Foot'+k,axis(X,d*step*16))
  L=rig.pose.bones['Leg'+k];L.location=L.bone.matrix_local.to_quaternion().inverted()@Vector((0,0,max(0,d*step)*.12))
 rig.pose.bones['Root'].location.y=lift
 for key in mouth.data.shape_keys.key_blocks[1:]:key.value={'Trumpet':horn,'Pout':pout}.get(key.name,0)
 s.render.filepath=os.path.join(os.path.dirname(os.path.abspath(__file__)),'frames',name+'.png');b.ops.render.render(write_still=True)
pose('idle');pose('blink',blink=1);pose('look',yaw=18,look=-12);pose('sleep',bend=9,nod=24,blink=1)
for i in range(1,6):
 t=i/5
 pose('peek%d'%i,bend=56*t,nod=-36*t,arm=-13+48*t,tip=-12*t,look=12*t,yaw=17*t,roll=5*t)
 pose('wave%d'%i,arm=-13+53*t,tip=-13+11*t,roll=5*t)
 pose('kiss%d'%i,yaw=-43*t,horn=max(0,(t-.2)/.8),pout=1-abs(t-.2)/.8 if i==1 else 0)
 pose('both%d'%i,arm=-13+54*t,tip=-13+9*t,yaw=-40,horn=1)
for i in range(8):
 t=sin(i*pi/4)
 pose('walk%d'%i,step=t,roll=7*t,yaw=45,bend=5,lift=.065*abs(t),arm=1+9*abs(t))
