"use client";

import React, { useRef, useMemo, useState } from 'react';
import { Canvas, useFrame, useThree } from '@react-three/fiber';
import { OrbitControls, Stars, Float, Sphere, MeshDistortMaterial } from '@react-three/drei';
import * as THREE from 'three';
import { useTheme } from 'next-themes';

function seededValue(seed: number) {
  const x = Math.sin(seed * 12.9898 + 78.233) * 43758.5453;
  return x - Math.floor(x);
}

// Constellation network points
function NetworkNodes({ count = 200, isLight = false }) {
  const mesh = useRef<THREE.InstancedMesh>(null);
  const dummy = useMemo(() => new THREE.Object3D(), []);
  
  const nodes = useMemo(() => {
    const temp = [];
    for (let i = 0; i < count; i++) {
      const radius = 10 + seededValue(i * 4 + 1) * 20;
      const theta = seededValue(i * 4 + 2) * 2 * Math.PI;
      const phi = Math.acos((seededValue(i * 4 + 3) * 2) - 1);
      
      const x = radius * Math.sin(phi) * Math.cos(theta);
      const y = radius * Math.sin(phi) * Math.sin(theta);
      const z = radius * Math.cos(phi);
      
      const speed = 0.001 + seededValue(i * 4 + 4) * 0.003;
      temp.push({ x, y, z, speed, initialAngle: theta });
    }
    return temp;
  }, [count]);

  useFrame((state) => {
    if (!mesh.current) return;
    
    nodes.forEach((node, i) => {
      node.initialAngle += node.speed;
      
      const radius = Math.sqrt(node.x * node.x + node.y * node.y + node.z * node.z);
      const theta = node.initialAngle;
      const phi = Math.acos(node.z / radius);
      
      const currentX = radius * Math.sin(phi) * Math.cos(theta);
      const currentY = radius * Math.sin(phi) * Math.sin(theta);
      
      // Floating effect
      const floatY = Math.sin(state.clock.elapsedTime * 0.5 + i) * 0.5;

      dummy.position.set(currentX, currentY + floatY, node.z);
      dummy.updateMatrix();
      mesh.current!.setMatrixAt(i, dummy.matrix);
    });
    mesh.current!.instanceMatrix.needsUpdate = true;
  });

  return (
    <instancedMesh ref={mesh} args={[undefined, undefined, count]}>
      <sphereGeometry args={[0.08, 8, 8]} />
      <meshBasicMaterial color={isLight ? "#9D4EDD" : "#ffffff"} transparent opacity={0.6} />
    </instancedMesh>
  );
}

// Lines connecting nodes (Simplified representation of synapses)
function SynapseLines({ isLight = false }) {
  const points = useMemo(() => {
    const pts = [];
    for (let i = 0; i < 50; i++) {
      pts.push(
        new THREE.Vector3((seededValue(i * 6 + 10) - 0.5) * 30, (seededValue(i * 6 + 11) - 0.5) * 30, (seededValue(i * 6 + 12) - 0.5) * 30),
        new THREE.Vector3((seededValue(i * 6 + 13) - 0.5) * 30, (seededValue(i * 6 + 14) - 0.5) * 30, (seededValue(i * 6 + 15) - 0.5) * 30)
      );
    }
    return pts;
  }, []);

  const lineGeometry = useMemo(() => {
    return new THREE.BufferGeometry().setFromPoints(points);
  }, [points]);

  const lineRef = useRef<THREE.LineSegments>(null);

  useFrame(({ clock }) => {
    if (lineRef.current) {
      lineRef.current.rotation.y = clock.getElapsedTime() * 0.05;
      lineRef.current.rotation.x = Math.sin(clock.getElapsedTime() * 0.05) * 0.2;
    }
  });

  return (
    <lineSegments ref={lineRef} geometry={lineGeometry}>
      <lineBasicMaterial color={isLight ? "#9D4EDD" : "#38bdf8"} transparent opacity={0.15} />
    </lineSegments>
  );
}

function BrainCore({ isLight = false }) {
  return (
    <Float speed={2} rotationIntensity={0.5} floatIntensity={1}>
      <Sphere args={[2, 64, 64]} position={[0, 0, 0]}>
        <MeshDistortMaterial 
          color={isLight ? "#c4b5fd" : "#1e1b4b"} 
          envMapIntensity={1} 
          clearcoat={1} 
          clearcoatRoughness={0.1} 
          metalness={0.9} 
          roughness={0.1}
          distort={0.4}
          speed={2}
        />
      </Sphere>
      {/* Outer glow */}
      <Sphere args={[2.5, 32, 32]} position={[0, 0, 0]}>
        <meshBasicMaterial color={isLight ? "#a78bfa" : "#6366f1"} transparent opacity={0.1} side={THREE.BackSide} />
      </Sphere>
    </Float>
  );
}

function MouseParallax() {
  const { camera, pointer } = useThree();
  const target = new THREE.Vector3();

  useFrame(() => {
    target.set(pointer.x * 2, pointer.y * 2, camera.position.z);
    camera.position.lerp(target, 0.02);
    camera.lookAt(0, 0, 0);
  });

  return null;
}

export function Hero3DScene() {
  const { theme } = useTheme();
  const isLight = theme === 'light';

  return (
    <div className={`absolute inset-0 z-10 w-full h-full pointer-events-none opacity-80 ${isLight ? 'mix-blend-multiply' : 'mix-blend-screen'}`}>
      <Canvas camera={{ position: [0, 0, 15], fov: 60 }}>
        {/* Lights */}
        <ambientLight intensity={0.2} />
        <directionalLight position={[10, 10, 10]} intensity={1} color="#6366f1" />
        <pointLight position={[-10, -10, -10]} intensity={2} color="#0ea5e9" />
        
        {/* Environment */}
        {!isLight && <Stars radius={50} depth={20} count={3000} factor={4} saturation={0.5} fade speed={1} />}
        
        {/* Complex Objects */}
        <BrainCore isLight={isLight} />
        <NetworkNodes count={300} isLight={isLight} />
        <SynapseLines isLight={isLight} />
        
        {/* Interactions */}
        <MouseParallax />
      </Canvas>
    </div>
  );
}
