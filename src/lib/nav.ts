import { u } from './url';

export interface NavItem {
  href: string;
  label: string;
}

/** Secciones principales (orden del menú). */
export const NAV: NavItem[] = [
  { href: u('/el-juego/'), label: 'El juego' },
  { href: u('/historia/'), label: 'Historia' },
  { href: u('/prensa/'), label: 'Prensa' },
  { href: u('/videos/'), label: 'Videos' },
  { href: u('/galeria/'), label: 'Galería' },
];

/** Secundarias (menú "Bonus" y footer). */
export const NAV_MORE: NavItem[] = [
  { href: u('/soundtrack/'), label: 'Soundtrack' },
  { href: u('/blockits/'), label: 'Blockits!' },
  { href: u('/piratas/'), label: 'Piratas' },
  { href: u('/creditos/'), label: 'Créditos' },
];

export const CTA: NavItem = { href: u('/jugalo/'), label: '¡Jugalo!' };
