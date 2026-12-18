export function todayKey(): string {
  const d = new Date();
  const pad = (n: number): string => (n < 10 ? '0' + n : '' + n);
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}

export function collectCheckDates(checkDates: string[] | undefined): string[] {
  if (Array.isArray(checkDates) && checkDates.length > 0) return checkDates;
  return [];
}