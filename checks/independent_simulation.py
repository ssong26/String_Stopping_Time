# Independent check: pairwise characteristic scheme. P=(u_x+u_t) by label; partner of s at time t is 2t-s. Needs numpy; about 45 s.
import numpy as np, math
def stop(P,L,Tmax):
    P=P.astype(float).copy();N=len(P);dt=L/N;idx=np.arange(N);last=0.;q=0
    for k in range(int(Tmax/dt)+1):
        j=(k-idx)%N
        d=P-P[j];m=np.minimum(np.abs(d)/2,dt)*np.sign(d);P=P-m
        r=np.abs(P-P[j]).max()
        if r>1e-9:last=(k+1)*dt
        elif (k+1)*dt-last>2*L+dt:break
    return last
def ext(up,u1): return np.concatenate([up+u1,(up-u1)[::-1]])
L=1.;n=1024;x=(np.arange(n)+.5)/n
bound=lambda P:np.ptp(P)+.5*L
print("tents (slopes a,-b): T vs a+b")
for a,b in [(1,1),(3,3),(.3,.3),(4,1),(6,2),(.75,.25),(9,3)]:
    xs=b/(a+b);P=ext(np.where(x<xs,a,-b),0*x);print(a,b,round(stop(P,L,40),4),a+b,bound(P))
print("parabolas");
for c in (.8,1.7,3.2,5.): print(c,round(stop(ext(c*(1-2*x),0*x),L,20),3),math.ceil(c-.5))
print("constant velocity: c, simulated T, c+ceil(c-1/2)")
for c in (.3,.6,1.,1.7,2.6): print(c,round(stop(ext(0*x,c+0*x),L,20),3),round(c+math.ceil(c-.5),3))
rng=np.random.default_rng(1);worst=(-9,);w2=-9;n=128
for t in range(6000):
    M=rng.choice([.05,.3,1,2,4]);kb=rng.choice([1,2,3,4,8,16,128]);
    f=lambda:np.repeat(rng.choice([-1,1],kb) if t%2 else rng.uniform(-1,1,kb),n//kb)[:n] if n%kb==0 else np.interp(np.arange(n),np.linspace(0,n,kb),rng.uniform(-1,1,kb))
    up=f();up=up-up.mean();u1=f()*rng.choice([0,.5,1]);P=M*ext(up,u1)
    T=stop(P,L,60);worst=max(worst,(T-bound(P),t));w2=max(w2,T-2*np.abs(P).max()-.5)
print("max T-bound",worst,"max T-(2|P0|+L/2)",w2)
