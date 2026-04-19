import { greet } from '@packages/utils';

export function showGreeting(name: string): string {
  return `UI: ${greet(name)}`;
}
