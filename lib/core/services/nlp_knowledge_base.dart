import 'package:flutter/material.dart';
import '../models/tactical_preset.dart';

class TacticalKnowledge {
  static final List<TacticalPreset> presets = [
    // --- CATEGORY: CYBER & INFRASTRUCTURE ---
    TacticalPreset(
      id: 'cyber_audit',
      label: 'CYBER INFRASTRUCTURE AUDIT',
      accentColor: Colors.purpleAccent,
      description: 'Audit parameter jaringan, interferensi kabel, dan kesehatan daya.',
      modules: ['wifi', 'network', 'magneto', 'battery'],
      keywords: [
        'hacker', 'wifi', 'internet', 'sinyal', 'ip address', 'mac address', 'kabel', 
        'router', 'modem', 'interferensi', 'elektromagnetik', 'emf', 'network', 
        'koneksi', 'gateway', 'server', 'dc', 'data center', 'lan', 'wan', 'port',
        'sniffing', 'packet', 'cyber', 'security', 'keamanan', 'penyusup', 'retdot'
      ],
    ),

    // --- CATEGORY: ROAD TRIP & NAVIGATION ---
    TacticalPreset(
      id: 'driving_trip',
      label: 'ROAD MISSION / DRIVING',
      accentColor: Colors.orangeAccent,
      description: 'Navigasi perjalanan jauh, pemantauan g-force, dan tekanan udara.',
      modules: ['geo', 'vibration', 'compass', 'baro', 'horizon'],
      keywords: [
        'nyetir', 'jalan', 'mobil', 'madiun', 'mudik', 'macet', 'tol', 'asphalt',
        'kecepatan', 'speed', 'km/h', 'arah', 'utara', 'barat', 'selatan', 'timur',
        'perjalanan', 'trip', 'adventure', 'driving', 'touring', 'rute', 'navigasi',
        'tracking', 'posisi', 'koordinat', 'gps', 'ketinggian', 'altitude', 'cuaca'
      ],
    ),

    // --- CATEGORY: MAKER & CONSTRUCTION ---
    TacticalPreset(
      id: 'handyman_work',
      label: 'TACTICAL HANDYMAN / MAKER',
      accentColor: Colors.amberAccent,
      description: 'Alat ukur presisi untuk instalasi fisik dan konstruksi bangunan.',
      modules: ['inclinometer', 'protractor', 'lux', 'proximity', 'magneto'],
      keywords: [
        'oprek', 'benerin', 'tukang', 'pasang', 'lemari', 'bangunan', 'atap', 'tembok',
        'miring', 'rata', 'waterpas', 'derajat', 'sudut', 'ukur', 'jarak', 'meteran',
        'pipa', 'bor', 'paku', 'kayu', 'besi', 'logam', 'scaffolding', 'konstruksi',
        'interior', 'lampu', 'terang', 'gelap', 'pencahayaan', 'dinding', 'presisi'
      ],
    ),

    // --- CATEGORY: ENVIRONMENT & SURVIVAL ---
    TacticalPreset(
      id: 'environment_scan',
      label: 'AMBIENT ENVIRONMENT SCAN',
      accentColor: Colors.cyanAccent,
      description: 'Pemantauan kondisi sekitar termasuk kebisingan dan tekanan atmosfer.',
      modules: ['acoustic', 'lux', 'baro', 'thermal', 'magneto'],
      keywords: [
        'berisik', 'suara', 'decibel', 'db', 'kebisingan', 'suhu', 'panas', 'dingin', 
        'hujan', 'mendung', 'tekanan', 'udara', 'atmosfer', 'hpa', 'kamar', 'bayi',
        'tidur', 'lingkungan', 'polusi', 'cahaya', 'lux', 'radiasi', 'anomali',
        'hantu', 'gaib', 'paranormal', 'deteksi', 'getaran', 'seismik', 'gempa'
      ],
    ),

    // --- CATEGORY: SYSTEM HEALTH ---
    TacticalPreset(
      id: 'device_diagnostic',
      label: 'SYSTEM HEALTH DIAGNOSTIC',
      accentColor: Colors.redAccent,
      description: 'Audit internal perangkat, memori, dan efisiensi daya.',
      modules: ['battery', 'storage', 'thermal', 'network'],
      keywords: [
        'sehat', 'rusak', 'lemot', 'panas', 'baterai', 'memori', 'storage', 'penyimpanan',
        'full', 'habis', 'voltase', 'arus', 'charging', 'cas', 'health', 'diagnosa',
        'performa', 'speedtest', 'benchmark', 'internal', 'sistem', 'android', 'os',
        'hardware', 'sensor', 'error', 'bug', 'crash', 'audit', 'monitoring'
      ],
    ),

    // --- CATEGORY: STEALTH & SURVEILLANCE ---
    TacticalPreset(
      id: 'stealth_ops',
      label: 'STEALTH & SURVEILLANCE',
      accentColor: Colors.greenAccent,
      description: 'Pemantauan pergerakan dan keberadaan objek secara senyap.',
      modules: ['proximity', 'acoustic', 'pedometer', 'magneto'],
      keywords: [
        'intai', 'pantau', 'gerak', 'langkah', 'kaki', 'pintu', 'masuk', 'keluar',
        'radar', 'tripwire', 'keamanan', 'satpam', 'jaga', 'malam', 'senyap',
        'stealth', 'spy', 'mata-mata', 'deteksi', 'objek', 'jarak', 'dekat', 'sadap'
      ],
    ),
  ];
}
