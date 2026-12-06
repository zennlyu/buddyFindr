/// Fluster-based drop-in replacement for google_maps_cluster_manager.
///
/// Provides the same public API surface (ClusterManager, Cluster, ClusterItem)
/// so that place_logic.dart / place_page.dart need minimal changes.
/// Uses fluster (supercluster algorithm) for clustering instead of geohash.
library cluster_compat;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:fluster/fluster.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'
    hide Cluster, ClusterManager;
import 'package:followcat/common/f_color.dart';

// ---------------------------------------------------------------------------
// ClusterItem mixin
// ---------------------------------------------------------------------------

/// Mixin for items that can be clustered on the map.
mixin ClusterItem {
  LatLng get location;
}

// ---------------------------------------------------------------------------
// Cluster<T>
// ---------------------------------------------------------------------------

/// Represents a cluster of one or more items.
class Cluster<T extends ClusterItem> {
  final Iterable<T> items;
  final LatLng location;

  Cluster(this.items, this.location);

  Cluster.fromItems(Iterable<T> items)
      : this.items = items,
        this.location = LatLng(
            items.fold<double>(0.0, (p, c) => p + c.location.latitude) /
                items.length,
            items.fold<double>(0.0, (p, c) => p + c.location.longitude) /
                items.length);

  int get count => items.length;
  bool get isMultiple => items.length > 1;

  /// Basic cluster marker id (matches original google_maps_cluster_manager).
  String getId() {
    return location.latitude.toString() +
        "_" +
        location.longitude.toString() +
        "_$count";
  }

  @override
  String toString() => 'Cluster(count: $count, location: $location)';
}

// ---------------------------------------------------------------------------
// Internal: Clusterable wrapper for fluster
// ---------------------------------------------------------------------------

class _ClusterPoint extends Clusterable {
  final ClusterItem item;

  _ClusterPoint({required this.item})
      : super(
          latitude: item.location.latitude,
          longitude: item.location.longitude,
          isCluster: false,
          markerId: '${item.location.latitude}_${item.location.longitude}',
        );

  _ClusterPoint.asCluster({
    required double latitude,
    required double longitude,
    required int clusterId,
    required int pointsSize,
    String? childMarkerId,
  })  : item = _EmptyItem(LatLng(latitude, longitude)),
        super(
          latitude: latitude,
          longitude: longitude,
          isCluster: true,
          clusterId: clusterId,
          pointsSize: pointsSize,
          childMarkerId: childMarkerId,
        );
}

class _EmptyItem with ClusterItem {
  final LatLng _loc;
  _EmptyItem(this._loc);
  @override
  LatLng get location => _loc;
}

// ---------------------------------------------------------------------------
// ClusterManager<T>
// ---------------------------------------------------------------------------

/// Manages clustering of items on a GoogleMap, using fluster internally.
class ClusterManager<T extends ClusterItem> {
  ClusterManager(
    this._items,
    this.updateMarkers, {
    Future<Marker> Function(Cluster<T>)? markerBuilder,
    this.stopClusteringZoom,
    this.radius = 150,
    this.minZoom = 0,
    this.maxZoom = 20,
  }) : this.markerBuilder = markerBuilder ?? _basicMarkerBuilder;

  /// Method to build markers from clusters.
  final Future<Marker> Function(Cluster<T>) markerBuilder;

  /// Callback to push updated markers to the map widget.
  final void Function(Set<Marker>) updateMarkers;

  /// Zoom level above which clustering stops (all items shown individually).
  final double? stopClusteringZoom;

  /// Cluster radius in pixels (fluster parameter).
  final int radius;

  /// Min/max zoom for fluster index.
  final int minZoom;
  final int maxZoom;

  GoogleMapController? _controller;
  Iterable<T> _items;
  double _zoom = 0;

  Iterable<T> get items => _items;

  /// Store the map controller for querying zoom / visible region.
  /// Accepts GoogleMapController (API change from original which took int mapId).
  void setMapId(GoogleMapController controller, {bool withUpdate = true}) {
    _controller = controller;
    if (withUpdate) updateMap();
  }

  /// Force a cluster recompute and marker refresh.
  void updateMap() {
    _updateClusters();
  }

  /// Replace all items and refresh.
  void setItems(List<T> newItems) {
    _items = newItems;
    updateMap();
  }

  /// Called on camera move; stores zoom. Pass forceUpdate: true to refresh.
  void onCameraMove(CameraPosition position, {bool forceUpdate = false}) {
    _zoom = position.zoom;
    if (forceUpdate) updateMap();
  }

  // -------------------------------------------------------------------------
  // Internal
  // -------------------------------------------------------------------------

  void _updateClusters() async {
    final clusters = await getMarkers();
    final Set<Marker> markers =
        Set.from(await Future.wait(clusters.map((m) => markerBuilder(m))));
    updateMarkers(markers);
  }

  Future<List<Cluster<T>>> getMarkers() async {
    if (_controller == null) return List.empty();

    final LatLngBounds bounds = await _controller!.getVisibleRegion();
    _zoom = await _controller!.getZoomLevel();

    // Filter to visible items (with slight inflation for smooth edges).
    final inflated = _inflateBounds(bounds, 0.3);
    final List<T> visibleItems =
        _items.where((i) => inflated.contains(i.location)).toList();

    if (visibleItems.isEmpty) return List.empty();

    // Above stopClusteringZoom, show every item individually.
    if (stopClusteringZoom != null && _zoom >= stopClusteringZoom!) {
      return visibleItems.map((i) => Cluster<T>.fromItems([i])).toList();
    }

    // Build fluster index.
    final points = visibleItems.map((i) => _ClusterPoint(item: i)).toList();

    final fluster = Fluster<_ClusterPoint>(
      minZoom: minZoom,
      maxZoom: maxZoom,
      radius: radius,
      extent: 2048,
      nodeSize: 64,
      points: points,
      createCluster: (BaseCluster? base, double? lng, double? lat) =>
          _ClusterPoint.asCluster(
        latitude: lat ?? 0,
        longitude: lng ?? 0,
        clusterId: base?.id ?? 0,
        pointsSize: base?.pointsSize ?? 1,
        childMarkerId: base?.childMarkerId,
      ),
    );

    // Query clusters in the visible bounding box.
    final bbox = [
      bounds.southwest.longitude,
      bounds.southwest.latitude,
      bounds.northeast.longitude,
      bounds.northeast.latitude,
    ];
    final zoomInt = _zoom.toInt().clamp(minZoom, maxZoom + 1);
    final results = fluster.clusters(bbox, zoomInt);

    // Convert fluster results back to Cluster<T>.
    final List<Cluster<T>> clusters = [];
    for (final r in results) {
      if (r.isCluster == true) {
        // It's a multi-point cluster; extract child points.
        final children = fluster.points(r.clusterId!);
        final childItems = children.map((c) => c.item).whereType<T>().toList();
        if (childItems.isNotEmpty) {
          clusters
              .add(Cluster<T>(childItems, LatLng(r.latitude!, r.longitude!)));
        }
      } else {
        // Single point.
        clusters.add(Cluster<T>.fromItems([r.item as T]));
      }
    }

    return clusters;
  }

  LatLngBounds _inflateBounds(LatLngBounds bounds, double extra) {
    final double maxLng = (180 - pow(10, -10.0)).toDouble();
    double lngDelta =
        extra * (bounds.northeast.longitude - bounds.southwest.longitude);
    double latDelta =
        extra * (bounds.northeast.latitude - bounds.southwest.latitude);

    double eLng = (bounds.northeast.longitude + lngDelta)
        .clamp(-maxLng, maxLng)
        .toDouble();
    double wLng = (bounds.southwest.longitude - lngDelta)
        .clamp(-maxLng, maxLng)
        .toDouble();

    return LatLngBounds(
      southwest: LatLng(
          (bounds.southwest.latitude - latDelta).clamp(-90.0, 90.0).toDouble(),
          wLng),
      northeast: LatLng(
          (bounds.northeast.latitude + latDelta).clamp(-90.0, 90.0).toDouble(),
          eLng),
    );
  }

  // -------------------------------------------------------------------------
  // Default marker builder (fallback if none provided)
  // -------------------------------------------------------------------------

  static Future<Marker> Function(Cluster) get _basicMarkerBuilder =>
      (cluster) async {
        return Marker(
          markerId: MarkerId(cluster.getId()),
          position: cluster.location,
          icon: await _getBasicClusterBitmap(cluster.isMultiple ? 125 : 75,
              text: cluster.isMultiple ? cluster.count.toString() : null),
        );
      };

  static Future<BitmapDescriptor> _getBasicClusterBitmap(int size,
      {String? text}) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..color = Colors.red;
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2.0, paint);

    if (text != null) {
      TextPainter painter = TextPainter(textDirection: TextDirection.ltr);
      painter.text = TextSpan(
        text: text,
        style: TextStyle(
            fontSize: size / 3,
            color: FColor.white,
            fontWeight: FontWeight.normal),
      );
      painter.layout();
      painter.paint(canvas,
          Offset(size / 2 - painter.width / 2, size / 2 - painter.height / 2));
    }

    final img = await recorder.endRecording().toImage(size, size);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(data!.buffer.asUint8List());
  }
}
