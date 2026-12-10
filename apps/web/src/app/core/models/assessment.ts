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

export interface Assessment {
  id: string;
  created_at: string;
  status: 'verified' | 'uncertain' | 'retake' | 'model_unavailable';
  quality: {
    blur_score: number;
    brightness: number;
    noise: number;
    acceptable: boolean;
    issues: string[];
  };
  plan: { denoise: boolean; enhance_contrast: boolean; reason: string } | null;
  prediction: Prediction | null;
  indicators: Record<string, number>;
  storage: { advice: string; source: string; source_url: string } | null;
  stages: string[];
  notes: string[];
  model_mode: string;
  explanation?: DecisionExplanation | null;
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
