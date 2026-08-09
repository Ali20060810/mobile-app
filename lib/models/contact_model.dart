/// ContactModel represents a frequent payee contact for quick money transfers.
class ContactModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String avatarUrl;

  const ContactModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatarUrl,
  });

  static const List<ContactModel> sampleContacts = [
    ContactModel(
      id: 'CNT_001',
      name: 'Sarah Jenkins',
      email: 'sarah.j@gmail.com',
      phone: '+1 (555) 392-1029',
      avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
    ),
    ContactModel(
      id: 'CNT_002',
      name: 'Rahul Sharma',
      email: 'rahul.s@tech.io',
      phone: '+1 (555) 882-9901',
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
    ),
    ContactModel(
      id: 'CNT_003',
      name: 'Aman Gupta',
      email: 'aman.gupta@wallet.org',
      phone: '+1 (555) 441-2093',
      avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
    ),
    ContactModel(
      id: 'CNT_004',
      name: 'Jessica Alba',
      email: 'jessica.a@design.co',
      phone: '+1 (555) 773-4012',
      avatarUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
    ),
    ContactModel(
      id: 'CNT_005',
      name: 'Michael Brown',
      email: 'mbrown@tech.org',
      phone: '+1 (555) 112-9984',
      avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150',
    ),
  ];
}
