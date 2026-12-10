export interface Prediction {
  produce: string;
  freshness: 'Fresh' | 'Semi-fresh' | 'Rotten';
  confidence: number;
  margin: number;
  alternatives: Record<string, number>;
  basis?: string | null;
}

export interface DecisionExplanation {
  summary: string;
  next_step: string;
  checks: { id: string; title: string; passed: boolean; detail: string }[];
  mirrored_prediction: Prediction | null;
}

export interface SpoilageRegion {
  /** Box position and size as fractions of the overlay image. */
  x: number;
  y: number;
  width: number;
  height: number;
  area_percent: number;
  model_evidence: number;
}

/** Occlusion-sensitivity heatmap plus colour-defect outlines for one assessment. */
export interface SpoilageMap {
  method: string;
  target: string;
  overlay: string;
  width: number;
  height: number;
  baseline_score: number;
  peak_evidence: number;
  /** Null when the produce could not be separated from the background. */
  affected_area_percent: number | null;
  regions: SpoilageRegion[];
  legend: string;
  notes: string[];
}

export interface Citation {
  id: string;
  title: string;
  url: string;
}

export interface ShelfLife {
  place: string;
  duration: string;
  note?: string | null;
  source: string;
}

/** Storage advice; fields after source_url are absent in reports saved before v0.3. */
export interface StorageGuidance {
  advice: string;
  source: string;
  source_url: string;
  produce?: string | null;
  freshness?: string | null;
  action?: 'store' | 'use_soon' | 'discard' | null;
  freshness_guidance?: string | null;
  location?: string | null;
  shelf_life?: ShelfLife[];
  ideal_temperature?: string | null;
  ethylene?: string | null;
  keep_apart?: string | null;
  safety?: string[];
  citations?: Citation[];
  phrased_by?: string;
  knowledge_version?: string | null;
  /** direct: knowledge-base entry; retrieved: RAG over the indexed sources; general: no match. */
  grounding?: 'direct' | 'retrieved' | 'general';
  /** Titles of the retrieved passages the advice used. */
  matched?: string[];
}

export type Freshness = Prediction['freshness'];

/** Is the item one of the produce kinds the classifier was trained on? */
export interface OpenSetCheck {
  supported: boolean;
  rule: 'either' | 'both' | 'clip' | 'ood';
  clip_score: number | null;
  clip_label: string | null;
  clip_threshold: number | null;
  ood_distance: number | null;
  ood_threshold: number | null;
  reasons: string[];
}

export interface EstimateCandidate {
  name: string;
  freshness: Freshness | null;
  probability: number;
  source: 'clip' | 'vision_llm';
}

/** Name and freshness of an item outside the trained classes; never verified. */
export interface ProduceEstimate {
  label: string;
  abstained: boolean;
  name: string | null;
  freshness: Freshness | null;
  confidence: number | null;
  agreement: 'agree' | 'name_only' | 'disagree' | 'single_source' | 'none';
  reason: string;
  evidence: string[];
  candidates: EstimateCandidate[];
  vision_model: string | null;
  trained_class: string | null;
}

export type SharpenMethod = 'none' | 'unsharp_mask' | 'wiener' | 'richardson_lucy';

export const sharpenLabels: Record<SharpenMethod, string> = {
  none: 'no sharpening',
  unsharp_mask: 'unsharp mask',
  wiener: 'Wiener deconvolution',
  richardson_lucy: 'Richardson–Lucy deconvolution',
};

/** Capture measurements; fields after issues are absent in reports saved before v0.4. */
export interface ImageQuality {
  blur_score: number;
  brightness: number;
  noise: number;
  acceptable: boolean;
  issues: string[];
  blur_effect?: number | null;
  scene_brightness?: number | null;
  blurred?: boolean;
  underexposed?: boolean;
  overexposed?: boolean;
  corrections?: string[];
  measured_on?: 'foreground' | 'whole_image';
}

export type AnalysisPlan = {
  denoise: boolean;
  enhance_contrast: boolean;
  sharpen?: SharpenMethod;
  exposure?: 'none' | 'brighten' | 'darken';
  reason: string;
  provider?: string;
};

/** One plan, preprocess, classify and verify pass of the assessment agent. */
export interface AgentStep {
  attempt: number;
  plan: AnalysisPlan;
  prediction: Prediction | null;
  outcome: 'verified' | 'uncertain' | 'model_unavailable' | 'outside_trained_classes';
  failed_checks: string[];
  selected: boolean;
  quality_after?: ImageQuality | null;
}

export interface Assessment {
  id: string;
  created_at: string;
  status: 'verified' | 'estimated' | 'uncertain' | 'retake' | 'model_unavailable';
  quality: ImageQuality;
  plan: AnalysisPlan | null;
  prediction: Prediction | null;
  indicators: Record<string, number>;
  storage: StorageGuidance | null;
  stages: string[];
  notes: string[];
  model_mode: string;
  explanation?: DecisionExplanation | null;
  spoilage_map?: SpoilageMap | null;
  agent_trace?: AgentStep[];
  open_set?: OpenSetCheck | null;
  estimate?: ProduceEstimate | null;
}

export interface Comparison {
  first: Assessment;
  second: Assessment;
  preferred: 'first' | 'second' | 'tie' | 'incomparable';
  reason: string;
}

export interface Health {
  status: string;
  model_ready: boolean;
  feature_mode: string;
  app_name: string;
}

export interface Inspection {
  quality: Assessment['quality'];
  plan: NonNullable<Assessment['plan']>;
  visualizations: Record<string, string>;
  histogram: Record<string, number[]>;
  feature_mode: string;
}
