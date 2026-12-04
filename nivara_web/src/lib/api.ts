import { expertsData } from "./data";

export interface PublicExpert {
  id: string;
  name: string;
  role: string;
  categoryId: string;
  image: string;
  rating: number;
  reviews: number;
  experience: number;
  languages: string[];
  pricePerMin: number;
  isOnline: boolean;
  gender: string;
  about: string;
  education: string;
  responseTime: string;
  successRate: string;
}

export interface FetchExpertsResult {
  experts: PublicExpert[];
  source: "live" | "fallback";
  errorMessage?: string;
}

const API_BASE_URL = (
  process.env.NEXT_PUBLIC_API_BASE_URL ||
  "https://mental-health-backend-5mt2.onrender.com"
).replace(/\/$/, "");

function mapBackendExpert(doc: Record<string, unknown>, categoryId: "psychiatrist" | "counselor"): PublicExpert {
  const firstName = String(doc.firstName || "").trim();
  const lastName = String(doc.lastName || "").trim();
  const fullName =
    String(doc.fullName || doc.name || "").trim() ||
    `${firstName} ${lastName}`.trim() ||
    (categoryId === "psychiatrist" ? "Verified Psychiatrist" : "Verified Counselor");

  const id = String(
    doc.psychiatristId || doc.counselorId || doc.userId || doc._id || Math.random().toString(36).slice(2)
  );
  const rawLangs = Array.isArray(doc.languages) ? doc.languages.map(String) : ["English", "Hindi"];
  const ratingVal = Number(doc.averageRating ?? doc.rating ?? 4.8);
  const expVal = Number(doc.experienceYears ?? doc.experience ?? 3);
  const rateVal = Number(doc.chatRate ?? doc.audioRate ?? doc.consultationFee ?? 20);

  return {
    id,
    name: fullName,
    role: String(doc.specialization || doc.department || (categoryId === "psychiatrist" ? "Psychiatrist" : "Counselor")),
    categoryId,
    image: String(
      doc.profileImage ||
        doc.avatar ||
        "https://images.unsplash.com/photo-1559839734-2b71ea197ec2?q=80&w=600&auto=format&fit=crop"
    ),
    rating: Number.isFinite(ratingVal) && ratingVal > 0 ? Number(ratingVal.toFixed(1)) : 4.8,
    reviews: Number(doc.totalReviews ?? doc.reviewCount ?? 0),
    experience: Number.isFinite(expVal) && expVal >= 0 ? expVal : 3,
    languages: rawLangs.length > 0 ? rawLangs : ["English"],
    pricePerMin: Number.isFinite(rateVal) && rateVal > 0 ? rateVal : 20,
    isOnline: Boolean(doc.isOnline ?? doc.isAvailable ?? false),
    gender: String(doc.gender || "Unspecified"),
    about: String(doc.bio || doc.about || "Verified mental wellness specialist on NIVARA."),
    education: String(doc.qualification || doc.education || "Verified Clinical Practitioner"),
    responseTime: "< 5 mins",
    successRate: "95%",
  };
}

export async function fetchPublicExperts(signal?: AbortSignal): Promise<FetchExpertsResult> {
  try {
    const [doctorsRes, counselorsRes] = await Promise.all([
      fetch(`${API_BASE_URL}/api/doctors?limit=50`, { signal }),
      fetch(`${API_BASE_URL}/api/counselors?limit=50`, { signal }),
    ]);

    if (!doctorsRes.ok && !counselorsRes.ok) {
      throw new Error(`Backend returned ${doctorsRes.status}/${counselorsRes.status}`);
    }

    const mapped: PublicExpert[] = [];

    if (doctorsRes.ok) {
      const dJson = await doctorsRes.json();
      const doctorsList = Array.isArray(dJson?.data) ? dJson.data : Array.isArray(dJson?.doctors) ? dJson.doctors : [];
      for (const doc of doctorsList) {
        mapped.push(mapBackendExpert(doc, "psychiatrist"));
      }
    }

    if (counselorsRes.ok) {
      const cJson = await counselorsRes.json();
      const counselorsList = Array.isArray(cJson?.data) ? cJson.data : Array.isArray(cJson?.counselors) ? cJson.counselors : [];
      for (const doc of counselorsList) {
        mapped.push(mapBackendExpert(doc, "counselor"));
      }
    }

    return {
      experts: mapped,
      source: "live",
    };
  } catch (err) {
    const message = err instanceof Error ? err.message : "Unable to reach backend API";
    return {
      experts: expertsData,
      source: "fallback",
      errorMessage: message,
    };
  }
}
