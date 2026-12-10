export interface LabTechnique {
  id: string;
  title: string;
  purpose: string;
  interpretation: string;
  image: string | null;
  status: string;
  metrics: Record<string, number>;
}

export interface LabResult {
  techniques: LabTechnique[];
  notes: string[];
}
