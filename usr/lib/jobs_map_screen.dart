import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:dio/dio.dart';

// Provides a simulated source of jobs and applies a jitter algorithm to overlapping coordinates.
class Job {
  final String id;
  final String title;
  final String company;
  LatLng location;

  Job({required this.id, required this.title, required this.company, required this.location});
}

class JobsMapScreen extends StatefulWidget {
  const JobsMapScreen({super.key});

  @override
  State<JobsMapScreen> createState() => _JobsMapScreenState();
}

class _JobsMapScreenState extends State<JobsMapScreen> {
  final MapController _mapController = MapController();
  List<Marker> _markers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAndProcessJobs();
  }

  void _fetchAndProcessJobs() async {
    // Simulate fetching jobs from a backend
    await Future.delayed(const Duration(seconds: 1));
    
    // Simulate overlapping jobs (all in London)
    List<Job> rawJobs = [
      Job(id: '1', title: 'Senior Flutter Dev', company: 'TechCorp', location: LatLng(51.5074, -0.1278)),
      Job(id: '2', title: 'Node.js Backend Engineer', company: 'DataSystems', location: LatLng(51.5074, -0.1278)),
      Job(id: '3', title: 'AI Researcher', company: 'FutureTech', location: LatLng(51.5074, -0.1278)),
      Job(id: '4', title: 'Frontend Developer', company: 'WebSolutions', location: LatLng(51.5154, -0.0978)),
      Job(id: '5', title: 'Full Stack Dev', company: 'StartupInc', location: LatLng(51.5154, -0.0978)),
    ];

    _markers = _applyJitterAndCreateMarkers(rawJobs);
    
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Marker> _applyJitterAndCreateMarkers(List<Job> jobs) {
    // Jitter / Dispersal Algorithm
    // Groups jobs by exact coordinate and offsets them slightly in a circle
    final Map<String, List<Job>> groupedJobs = {};
    for (var job in jobs) {
      final key = '${job.location.latitude}_${job.location.longitude}';
      groupedJobs.putIfAbsent(key, () => []).add(job);
    }

    final List<Marker> processedMarkers = [];
    final random = Random();

    for (var entry in groupedJobs.entries) {
      final jobsAtLocation = entry.value;
      if (jobsAtLocation.length == 1) {
        processedMarkers.add(_buildMarker(jobsAtLocation.first));
      } else {
        // Disperse overlapping jobs
        const double baseRadius = 0.0003; // degrees offset
        for (int i = 0; i < jobsAtLocation.length; i++) {
          final angle = (2 * pi / jobsAtLocation.length) * i;
          final radius = baseRadius * (1 + random.nextDouble() * 0.2); // slight random variance
          final offsetLat = jobsAtLocation[i].location.latitude + (radius * cos(angle));
          final offsetLng = jobsAtLocation[i].location.longitude + (radius * sin(angle));
          
          jobsAtLocation[i].location = LatLng(offsetLat, offsetLng);
          processedMarkers.add(_buildMarker(jobsAtLocation[i]));
        }
      }
    }
    return processedMarkers;
  }

  Marker _buildMarker(Job job) {
    return Marker(
      width: 40.0,
      height: 40.0,
      point: job.location,
      child: GestureDetector(
        onTap: () {
          _showJobDetails(job);
        },
        child: const Icon(
          Icons.location_on,
          color: Colors.redAccent,
          size: 40.0,
        ),
      ),
    );
  }

  void _showJobDetails(Job job) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16.0),
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(job.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(job.company, style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JobMap'),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(51.5074, -0.1278), // London
              initialZoom: 12.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.jobmap',
                // Using standard tile caching strategies or network tile providers via flutter_map v7
                retinaMode: true,
              ),
              MarkerClusterLayerWidget(
                options: MarkerClusterLayerOptions(
                  maxClusterRadius: 45,
                  size: const Size(40, 40),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(50),
                  maxZoom: 15,
                  markers: _markers,
                  builder: (context, markers) {
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.blue,
                      ),
                      child: Center(
                        child: Text(
                          markers.length.toString(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
        ),
    );
  }
}
