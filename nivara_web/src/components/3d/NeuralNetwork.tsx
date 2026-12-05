"use client";

import React, { useRef, useMemo } from 'react';
import { useFrame } from '@react-three/fiber';
import { Stars } from '@react-three/drei';
import * as THREE from 'three';

function seededValue(seed: number) {
  const x = Math.sin(seed * 12.9898 + 78.233) * 43758.5453;
  return x - Math.floor(x);
}

function BrainParticles({ count = 200 }) {
  const mesh = useRef<THREE.InstancedMesh>(null);
  
  const dummy = useMemo(() => new THREE.Object3D(), []);
  
  const particles = useMemo(() => {
    const temp = [];
    for (let i = 0; i < count; i++) {
      const t = seededValue(i * 6 + 1) * 100;
      const factor = 20 + seededValue(i * 6 + 2) * 50;
      // Extremely slow speed for a calming, "breathing" effect
      const speed = 0.001 + seededValue(i * 6 + 3) / 2000;
      
      const theta = seededValue(i * 6 + 4) * Math.PI * 2;
      const phi = Math.acos((seededValue(i * 6 + 5) * 2) - 1);
      const r = 10 + seededValue(i * 6 + 6) * 4;
      
      const xFactor = r * Math.sin(phi) * Math.cos(theta);
      const yFactor = r * Math.sin(phi) * Math.sin(theta);
      const zFactor = r * Math.cos(phi);
      
      temp.push({ t, factor, speed, xFactor, yFactor, zFactor });
    }
    return temp;
  }, [count]);

  useFrame((state) => {
    particles.forEach((particle, i) => {
      const { factor, speed, xFactor, yFactor, zFactor } = particle;
      const t = (particle.t += speed);
      
      // Soft, very slow pulsating size
      const s = 0.2 + (Math.cos(t * 0.5) * 0.1); 
      
      // Extremely gentle drifting
      dummy.position.set(
        xFactor + Math.cos((t / 20) * factor) * 0.2,
        yFactor + Math.sin((t / 20) * factor) * 0.2,
        zFactor + Math.cos((t / 20) * factor) * 0.2
      );
      dummy.scale.set(s, s, s);
      dummy.updateMatrix();
      if (mesh.current) {
        mesh.current.setMatrixAt(i, dummy.matrix);
      }
    });
    if (mesh.current) {
      mesh.current.instanceMatrix.needsUpdate = true;
      // Very slow rotation of the entire cluster
      mesh.current.rotation.y = state.clock.elapsedTime * 0.02;
      mesh.current.rotation.x = state.clock.elapsedTime * 0.01;
    }
  });

  return (
    <>
      <ambientLight intensity={0.5} />
      {/* Softer, cooler colors for a calming effect */}
      <pointLight position={[10, 10, 10]} intensity={2} color="#60A5FA" />
      <pointLight position={[-10, -10, -10]} intensity={2} color="#818CF8" />
      <instancedMesh ref={mesh} args={[undefined, undefined, count]}>
        <sphereGeometry args={[0.15, 16, 16]} />
        <meshStandardMaterial 
          color="#93C5FD" 
          emissive="#3B82F6" 
          emissiveIntensity={0.5} 
          transparent
          opacity={0.6}
          toneMapped={false} 
        />
      </instancedMesh>
    </>
  );
}

export function NeuralNetwork() {
  return (
    <>
      {/* 
        Significantly reduced star count, size, and speed to prevent feeling overwhelmed.
      */}
      <Stars radius={150} depth={50} count={300} factor={2} saturation={0} fade speed={0.2} />
      <BrainParticles count={250} />
    </>
  );
}

