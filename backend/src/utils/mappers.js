/**
 * Database row → JSON exactly as the Flutter models' fromJson() expect.
 * Ids are sent as strings because the app stores them as String.
 */

const iso = (d) => (d instanceof Date ? d.toISOString() : d ?? null);

const user = (r) => ({
  id: String(r.id),
  fullName: r.full_name,
  email: r.email,
  avatarUrl: r.avatar_url,
  preferredLocation: r.preferred_location,
  role: r.role,
});

const category = (r) => ({
  id: r.id,
  name: r.name,
  description: r.description,
  iconKey: r.icon_key,
  colourKey: r.colour_key,
});

const wasteItem = (r) => ({
  id: r.id,
  name: r.name,
  categoryId: r.category_id,
  description: r.description,
  imageUrl: r.image_url,
  disposalStatus: r.disposal_status,
  disposalInstructions: r.disposal_instructions ?? [],
  preparationSteps: r.preparation_steps ?? [],
  warnings: r.warnings ?? [],
  updatedAt: iso(r.updated_at),
  source: r.source,
});

const centre = (r) => {
  const json = {
    id: r.id,
    name: r.name,
    address: r.address,
    latitude: r.latitude,
    longitude: r.longitude,
    acceptedCategoryIds: r.accepted_category_ids ?? [],
    operatingHours: r.operating_hours,
    contactNumber: r.contact_number,
    description: r.description,
    updatedAt: iso(r.updated_at),
    isDemo: r.is_demo,
  };
  if (r.distance_km !== undefined && r.distance_km !== null) {
    json.distanceKm = Math.round(Number(r.distance_km) * 100) / 100;
  }
  return json;
};

const campaign = (r) => ({
  id: r.id,
  title: r.title,
  description: r.description,
  organiser: r.organiser,
  locationName: r.location_name,
  latitude: r.latitude,
  longitude: r.longitude,
  startsAt: iso(r.starts_at),
  endsAt: iso(r.ends_at),
  acceptedCategoryIds: r.accepted_category_ids ?? [],
  contactNumber: r.contact_number,
  isDemo: r.is_demo,
  updatedAt: iso(r.updated_at),
});

const report = (r) => ({
  id: String(r.id),
  userId: String(r.user_id),
  category: r.category,
  description: r.description,
  imageUrl: r.image_url,
  latitude: r.latitude,
  longitude: r.longitude,
  locationDescription: r.location_description,
  status: r.status,
  createdAt: iso(r.created_at),
  updatedAt: iso(r.updated_at),
  adminResponse: r.admin_response,
});

const notification = (r) => ({
  id: String(r.id),
  title: r.title,
  message: r.message,
  type: r.type,
  isRead: r.is_read,
  createdAt: iso(r.created_at),
  relatedEntityId: r.related_entity_id,
});

/** collection_schedules row → CollectionReminder JSON. */
const reminder = (r) => ({
  id: String(r.id),
  title: r.title,
  scheduledDateTime: iso(r.scheduled_at),
  category: r.category,
  location: r.location,
  isEnabled: true,
  source: r.source,
});

const activity = (r) => ({
  id: String(r.id),
  userId: String(r.user_id),
  wasteItemId: r.waste_item_id,
  activityType: r.activity_type,
  createdAt: iso(r.created_at),
});

const scan = (r) => ({
  identified: true,
  id: String(r.id),
  suggestedItem: r.suggested_item,
  suggestedCategory: r.suggested_category,
  matchedWasteItemId: r.matched_waste_item_id,
  aiDisposalSteps: r.ai_disposal_steps,
  aiWarnings: r.ai_warnings,
  createdAt: iso(r.created_at),
  confirmationStatus: r.confirmation_status,
});

module.exports = { user, category, wasteItem, centre, campaign, report, notification, reminder, activity, scan };
