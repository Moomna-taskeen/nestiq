class Agent {
  final String id;
  final String name;
  final String avatarUrl;
  final double rating;
  final int reviewsCount;

  const Agent({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.rating,
    required this.reviewsCount,
  });
}

class Property {
  final String id;
  final String title;
  final String location;
  final double price;
  final String imageUrl;
  final List<String> images;
  final int bedrooms;
  final int bathrooms;
  final int garages;
  final double areaSqm;
  final String description;
  final double latitude;
  final double longitude;
  final bool isFeatured;
  final Agent agent;
  final String propertyType;
  final String city;

  const Property({
    required this.id,
    required this.title,
    required this.location,
    required this.price,
    required this.imageUrl,
    this.images = const [],
    required this.bedrooms,
    required this.bathrooms,
    this.garages = 0,
    this.areaSqm = 0.0,
    this.description = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.isFeatured = false,
    this.agent = const Agent(
      id: '0',
      name: 'Unknown Agent',
      avatarUrl: 'https://i.pravatar.cc/150?u=0',
      rating: 0.0,
      reviewsCount: 0,
    ),
    this.propertyType = 'house',
    this.city = 'Unknown',
  });

  static List<Property> get mocks => [
    const Property(
      id: '1',
      title: 'Modern Luxury Villa',
      location: 'Beverly Hills, CA',
      price: 2500000,
      imageUrl: 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?q=80&w=800',
      images: [
        'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?q=80&w=800',
        'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?q=80&w=800',
        'https://images.unsplash.com/photo-1600607687931-cebf10cb4cb0?q=80&w=800',
      ],
      bedrooms: 4,
      bathrooms: 3,
      garages: 2,
      areaSqm: 350.0,
      description: 'Experience unparalleled luxury in this stunning modern villa located in the heart of Beverly Hills. Featuring sweeping views, infinity pool, custom Italian finishes, an automated smart home system, and an expansive outdoor entertainment center. This home provides the ultimate statement in contemporary living. Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
      latitude: 34.0736,
      longitude: -118.4004,
      isFeatured: true,
      agent: Agent(id: 'a1', name: 'Sarah Jessica Parker', avatarUrl: 'https://i.pravatar.cc/150?img=5', rating: 4.9, reviewsCount: 124),
      propertyType: 'villa',
      city: 'Beverly Hills',
    ),
    const Property(
      id: '2',
      title: 'Cozy Downtown Apartment',
      location: 'Manhattan, NY',
      price: 850000,
      imageUrl: 'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?q=80&w=800',
      images: [
        'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?q=80&w=800',
      ],
      bedrooms: 2,
      bathrooms: 2,
      garages: 0,
      areaSqm: 95.0,
      description: 'Nested right in the middle of Manhattan...',
      latitude: 40.7831,
      longitude: -73.9712,
      agent: Agent(id: 'a2', name: 'James Doe', avatarUrl: 'https://i.pravatar.cc/150?img=11', rating: 4.5, reviewsCount: 42),
      propertyType: 'apartment',
      city: 'New York',
    ),
    const Property(
      id: '3',
      title: 'Seaside Mansion',
      location: 'Malibu, CA',
      price: 5400000,
      imageUrl: 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?q=80&w=800',
      images: [
        'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?q=80&w=800',
      ],
      bedrooms: 5,
      bathrooms: 4,
      garages: 3,
      areaSqm: 680.0,
      latitude: 34.0259,
      longitude: -118.7798,
      isFeatured: true,
      agent: Agent(id: 'a1', name: 'Sarah Jessica Parker', avatarUrl: 'https://i.pravatar.cc/150?img=5', rating: 4.9, reviewsCount: 124),
      propertyType: 'villa',
      city: 'Malibu',
    ),
    const Property(
      id: '4',
      title: 'Suburban Family Home',
      location: 'Austin, TX',
      price: 450000,
      imageUrl: 'https://images.unsplash.com/photo-1583608205776-bfd35f0d9f83?q=80&w=800',
      images: [
        'https://images.unsplash.com/photo-1583608205776-bfd35f0d9f83?q=80&w=800',
      ],
      bedrooms: 3,
      bathrooms: 2,
      garages: 2,
      areaSqm: 210.0,
      latitude: 30.2672,
      longitude: -97.7431,
      agent: Agent(id: 'a3', name: 'William Smith', avatarUrl: 'https://i.pravatar.cc/150?img=33', rating: 4.8, reviewsCount: 88),
      propertyType: 'house',
      city: 'Austin',
    ),
  ];
}
