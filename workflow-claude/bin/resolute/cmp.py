import sys
def ppm(p):
    d=open(p,'rb').read(); parts=d.split(b'\n',3); w,h=map(int,parts[1].split()); return w,h,parts[3]
def diff(a,b,w,h,flip):
    rl=w*3; tot=0; bad=0; n=w*h
    for y in range(0,h,2):
        ya=y; yb=(h-1-y) if flip else y
        ra=a[ya*rl:(ya+1)*rl]; rb=b[yb*rl:(yb+1)*rl]
        if ra!=rb:
            for x in range(0,rl,3*4):
                d=abs(ra[x]-rb[x])+abs(ra[x+1]-rb[x+1])+abs(ra[x+2]-rb[x+2])
                tot+=d
                if d>12: bad+=1
    s=(h//2)*(w//4)
    return tot/(s*3), bad/s
w1,h1,a=ppm(sys.argv[1]); w2,h2,b=ppm(sys.argv[2])
print("tailles",(w1,h1),(w2,h2))
if (w1,h1)!=(w2,h2): print("CMP tailles différentes"); sys.exit(1)
m0,b0=diff(a,b,w1,h1,False); m1,b1=diff(a,b,w1,h1,True)
print("CMP direct   : écart moyen %.2f, pixels différents %.4f"%(m0,b0))
print("CMP retourné : écart moyen %.2f, pixels différents %.4f"%(m1,b1))
print("CMP verdict :", "orientation identique" if b0<=b1 else "VERTICALEMENT INVERSÉ")
