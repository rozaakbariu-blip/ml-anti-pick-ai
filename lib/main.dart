import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart' hide Hero;
import 'package:shared_preferences/shared_preferences.dart';

// ============ MODELS ============

class MlHero {
  final String id, name, role;
  final List<String> lanes, tags;
  final Map<String, double> counters;
  const MlHero(this.id, this.name, this.role, this.lanes, this.counters, this.tags);
}

class Item {
  final String id, name;
  final List<String> forRoles, countersTags;
  final String note;
  const Item(this.id, this.name, this.forRoles, this.countersTags, this.note);
}

class BattleSpell {
  final String id, name, emoji, role;
  const BattleSpell(this.id, this.name, this.emoji, this.role);
}

class DraftState {
  String rank = 'Epic';
  String team = 'Blue';
  String lane = 'Gold';
  List<String> allyPicks = [];
  List<String> enemyPicks = [];
  List<String> allyBans = [];
  List<String> enemyBans = [];

  int get bansPerTeam {
    if (rank == 'Epic') return 3;
    if (rank == 'Legend') return 4;
    return 5;
  }

  Set<String> get allBans => {...allyBans, ...enemyBans};
  Set<String> get allPicks => {...allyPicks, ...enemyPicks};

  Map<String, dynamic> toJson() => {
        'rank': rank, 'team': team, 'lane': lane,
        'allyPicks': allyPicks, 'enemyPicks': enemyPicks,
        'allyBans': allyBans, 'enemyBans': enemyBans,
      };

  factory DraftState.fromJson(Map<String, dynamic> j) => DraftState()
    ..rank = j['rank'] ?? 'Epic'
    ..team = j['team'] ?? 'Blue'
    ..lane = j['lane'] ?? 'Gold'
    ..allyPicks = List<String>.from(j['allyPicks'] ?? [])
    ..enemyPicks = List<String>.from(j['enemyPicks'] ?? [])
    ..allyBans = List<String>.from(j['allyBans'] ?? [])
    ..enemyBans = List<String>.from(j['enemyBans'] ?? []);
}

// ============ 15 BATTLE SPELLS ============

const List<BattleSpell> spells = [
  BattleSpell('ret_flame', 'Retribution (Flame)', '🗡️', 'Jungle'),
  BattleSpell('ret_ice', 'Retribution (Ice)', '❄️', 'Jungle'),
  BattleSpell('ret_bloody', 'Retribution (Bloody)', '🩸', 'Jungle'),
  BattleSpell('execute', 'Execute', '⚔️', 'Finisher'),
  BattleSpell('inspire', 'Inspire', '⚡', 'Marksman/Fighter'),
  BattleSpell('sprint', 'Sprint', '💨', 'Mobile'),
  BattleSpell('revitalize', 'Revitalize', '💚', 'Support'),
  BattleSpell('aegis', 'Aegis', '🛡️', 'Support/Tank'),
  BattleSpell('petrify', 'Petrify', '🪨', 'Tank/Fighter'),
  BattleSpell('purify', 'Purify', '💫', 'Anti-CC'),
  BattleSpell('flameshot', 'Flameshot', '🔥', 'Mage'),
  BattleSpell('flicker', 'Flicker', '✨', 'Escape'),
  BattleSpell('arrival', 'Arrival', '🌀', 'Split-push'),
  BattleSpell('vengeance', 'Vengeance', '💢', 'Fighter/Tank'),
  BattleSpell('healing', 'Healing', '💖', 'Default'),
];

BattleSpell spellById(String id) =>
    spells.firstWhere((s) => s.id == id, orElse: () => spells.first);

// ============ 134 HEROES ============

MlHero H(String id, String name, String role, List<String> lanes,
    [Map<String, double> c = const {}, List<String> t = const []]) =>
    MlHero(id, name, role, lanes, c, t);

final List<MlHero> heroes = [
  H('aamon', 'Aamon', 'Assassin', ['Jungle'], {'ling': 3.0, 'lancelot': 2.5}, ['dive', 'burst']),
  H('akai', 'Akai', 'Tank', ['Roam'], {'fanny': 4.0, 'ling': 3.0}, ['tanky', 'cc']),
  H('aldous', 'Aldous', 'Fighter', ['EXP'], {'chou': 2.5, 'zilong': 2.0}, ['fighter', 'tanky']),
  H('alice', 'Alice', 'Mage/Tank', ['EXP', 'Mid'], {'estes': 3.6, 'miya': 3.0, 'layla': 3.0}, ['sustained', 'tanky', 'magic']),
  H('alpha', 'Alpha', 'Fighter', ['EXP', 'Jungle'], {'zilong': 3.0, 'chou': 2.5}, ['sustained', 'fighter']),
  H('alucard', 'Alucard', 'Fighter/Assassin', ['EXP', 'Jungle'], {'miya': 3.5, 'layla': 3.5}, ['sustain', 'healer', 'fighter']),
  H('angela', 'Angela', 'Support', ['Roam'], {'fanny': 3.0, 'ling': 3.0}, ['healer', 'support']),
  H('argus', 'Argus', 'Fighter', ['EXP'], {'chou': 2.5, 'zilong': 2.5}, ['sustain', 'tanky', 'fighter']),
  H('arlott', 'Arlott', 'Fighter/Assassin', ['EXP', 'Jungle'], {'zhuxin': 3.5, 'zilong': 3.0, 'chou': 2.5}, ['burst', 'tanky', 'fighter']),
  H('atlas', 'Atlas', 'Tank', ['Roam'], {'eudora': 3.1, 'nana': 2.4, 'miya': 3.5}, ['cc', 'engage', 'tanky']),
  H('aulus', 'Aulus', 'Fighter', ['EXP', 'Jungle'], {'zilong': 2.5, 'chou': 2.0}, ['sustained', 'fighter']),
  H('aurora', 'Aurora', 'Mage', ['Mid'], {'miya': 3.5, 'layla': 3.5}, ['burst', 'cc', 'magic']),
  H('badang', 'Badang', 'Fighter', ['EXP'], {'esmeralda': 2.3, 'zilong': 2.5, 'chou': 2.0}, ['cc', 'fighter']),
  H('balmond', 'Balmond', 'Fighter', ['EXP', 'Jungle'], {'saber': 3.5, 'zilong': 2.5}, ['tanky', 'fighter']),
  H('bane', 'Bane', 'Fighter/Mage', ['EXP', 'Mid'], {'miya': 3.0, 'layla': 3.0}, ['sustained', 'fighter']),
  H('barats', 'Barats', 'Tank/Fighter', ['EXP', 'Roam'], {'zilong': 3.0, 'chou': 2.5}, ['tanky', 'cc', 'fighter']),
  H('baxia', 'Baxia', 'Tank', ['Roam'], {'obsidia': 4.3, 'miya': 3.0}, ['tanky', 'antiHeal', 'cc']),
  H('beatrix', 'Beatrix', 'Marksman', ['Gold'], {'hanabi': 3.3}, ['burst', 'sustained', 'physical']),
  H('belerick', 'Belerick', 'Tank', ['Roam'], {'miya': 3.8, 'zilong': 4.0}, ['tanky', 'cc', 'reflect']),
  H('benedetta', 'Benedetta', 'Assassin/Fighter', ['Jungle', 'EXP'], {'miya': 3.5, 'layla': 3.5}, ['dive', 'burst']),
  H('brody', 'Brody', 'Marksman', ['Gold'], {}, ['burst', 'physical']),
  H('bruno', 'Bruno', 'Marksman', ['Gold'], {}, ['burst', 'physical']),
  H('carmilla', 'Carmilla', 'Support/Tank', ['Roam'], {'miya': 3.0, 'layla': 3.0}, ['support', 'tanky']),
  H('cecilion', 'Cecilion', 'Mage', ['Mid'], {'miya': 3.5, 'layla': 3.5}, ['poke', 'burst', 'magic']),
  H('change', 'Chang\'e', 'Mage', ['Mid'], {'miya': 3.5, 'layla': 3.5}, ['sustained', 'magic']),
  H('chip', 'Chip', 'Support/Tank', ['Roam'], {'fanny': 3.0, 'ling': 3.0}, ['support', 'tanky', 'mobile']),
  H('chou', 'Chou', 'Fighter', ['EXP', 'Roam'], {'hayabusa': 4.0, 'lancelot': 4.0, 'ling': 3.5}, ['tanky', 'cc', 'antiDive', 'mobile']),
  H('cici', 'Cici', 'Fighter', ['EXP'], {'zilong': 2.5, 'chou': 2.0}, ['sustained', 'fighter']),
  H('claude', 'Claude', 'Marksman', ['Gold'], {}, ['sustained', 'physical']),
  H('clint', 'Clint', 'Marksman', ['Gold'], {}, ['burst', 'physical']),
  H('cyclops', 'Cyclops', 'Mage', ['Mid'], {'lolita': 9.3, 'zhuxin': 3.0, 'miya': 3.5}, ['sustained', 'magic']),
  H('diggie', 'Diggie', 'Support', ['Roam'], {'zhuxin': 3.2, 'fanny': 3.0}, ['support', 'cc']),
  H('dori', 'Dori', 'Mage', ['Mid'], {}, ['cc', 'magic']),
  H('dyrroth', 'Dyrroth', 'Fighter', ['EXP'], {'thamus': 1.9, 'zilong': 3.0, 'chou': 2.5}, ['tankShred', 'burst', 'fighter']),
  H('edith', 'Edith', 'Tank/Marksman', ['EXP', 'Gold'], {'miya': 3.5, 'layla': 3.5}, ['tanky', 'cc']),
  H('esmeralda', 'Esmeralda', 'Mage/Tank', ['EXP', 'Mid'], {'lolita': 5.3, 'badang': 2.3, 'miya': 3.5}, ['sustain', 'tanky', 'magic']),
  H('estes', 'Estes', 'Support', ['Roam'], {'alice': 3.6, 'fanny': 3.0, 'ling': 3.0}, ['healer', 'support']),
  H('eudora', 'Eudora', 'Mage', ['Mid'], {'atlas': 3.1, 'masha': 2.9, 'miya': 3.5}, ['burst', 'cc', 'magic']),
  H('fanny', 'Fanny', 'Assassin', ['Jungle'], {'saber': 4.0, 'yisun': 3.8, 'lukas': 3.8, 'khufra': 4.0, 'kaja': 3.5}, ['dive', 'mobile', 'burst']),
  H('faramis', 'Faramis', 'Support/Mage', ['Roam', 'Mid'], {'zhuxin': 3.0, 'miya': 3.0, 'layla': 3.0}, ['healer', 'support']),
  H('floryn', 'Floryn', 'Support', ['Roam'], {'fanny': 3.0, 'ling': 3.0}, ['healer', 'support']),
  H('franco', 'Franco', 'Tank', ['Roam'], {'hayabusa': 3.5, 'miya': 3.5}, ['cc', 'pick', 'tanky']),
  H('fredrinn', 'Fredrinn', 'Fighter/Tank', ['EXP', 'Jungle'], {'valir': 4.4, 'hayabusa': 4.0, 'zilong': 3.0}, ['tanky', 'fighter']),
  H('freya', 'Freya', 'Fighter', ['EXP'], {'phoveus': 3.5, 'minsitthar': 4.0, 'zilong': 3.0}, ['burst', 'sustain', 'fighter']),
  H('gatotkaca', 'Gatotkaca', 'Tank/Fighter', ['Roam', 'EXP'], {'miya': 3.5, 'zilong': 4.0}, ['cc', 'tanky']),
  H('gloo', 'Gloo', 'Tank', ['Roam', 'EXP'], {'sun': 5.0, 'nana': 2.8, 'miya': 3.0}, ['tanky', 'cc']),
  H('gord', 'Gord', 'Mage', ['Mid'], {}, ['poke', 'burst', 'magic']),
  H('granger', 'Granger', 'Marksman', ['Gold'], {}, ['burst', 'physical']),
  H('grock', 'Grock', 'Tank/Fighter', ['Roam', 'EXP'], {'hayabusa': 4.5, 'miya': 3.0}, ['tanky', 'cc']),
  H('guinevere', 'Guinevere', 'Fighter', ['EXP'], {'miya': 3.5, 'layla': 3.5}, ['burst', 'cc', 'dive', 'fighter']),
  H('gusion', 'Gusion', 'Assassin', ['Jungle'], {'miya': 3.5, 'layla': 3.5}, ['dive', 'burst']),
  H('hanabi', 'Hanabi', 'Marksman', ['Gold'], {}, ['sustained', 'physical']),
  H('hanzo', 'Hanzo', 'Assassin', ['Jungle'], {'miya': 3.0, 'layla': 3.0}, ['dive', 'burst']),
  H('harith', 'Harith', 'Mage', ['Mid'], {'suyou': 1.9, 'zetian': 2.0}, ['sustain', 'magic']),
  H('harley', 'Harley', 'Assassin/Mage', ['Jungle', 'Mid'], {'lolita': 4.0, 'suyou': 1.6, 'miya': 3.5}, ['dive', 'burst', 'magic']),
  H('hayabusa', 'Hayabusa', 'Assassin', ['Jungle'], {'saber': 4.5, 'fredrinn': 4.0, 'khufra': 4.0, 'popol': 3.5, 'yin': 3.5, 'zhuxin': 4.0}, ['dive', 'mobile', 'burst']),
  H('helcurt', 'Helcurt', 'Assassin', ['Jungle'], {'xavier': 2.9, 'zilong': 4.0}, ['dive', 'silence', 'burst']),
  H('hilda', 'Hilda', 'Fighter/Tank', ['EXP', 'Roam'], {'zhuxin': 2.5, 'zilong': 2.5}, ['tanky', 'cc', 'fighter']),
  H('hirara', 'Hirara', 'Assassin', ['Jungle'], {'miya': 3.5, 'layla': 3.5}, ['dive', 'burst']),
  H('hylos', 'Hylos', 'Tank', ['Roam', 'EXP'], {'miya': 3.0, 'layla': 3.0}, ['tanky', 'cc']),
  H('irithel', 'Irithel', 'Marksman', ['Gold'], {}, ['sustained', 'physical']),
  H('ixia', 'Ixia', 'Marksman', ['Gold'], {}, ['sustained', 'physical']),
  H('jawhead', 'Jawhead', 'Fighter', ['EXP', 'Roam'], {'zilong': 3.0, 'chou': 2.5}, ['tanky', 'cc', 'dive', 'fighter']),
  H('johnson', 'Johnson', 'Tank/Support', ['Roam'], {'dyrroth': 2.0, 'miya': 3.5}, ['cc', 'engage', 'tanky']),
  H('joy', 'Joy', 'Assassin', ['Jungle'], {'natan': 4.5, 'sun': 4.5, 'miya': 3.5}, ['dive', 'mobile', 'burst']),
  H('julian', 'Julian', 'Fighter/Mage', ['EXP', 'Jungle'], {'zilong': 3.0, 'chou': 2.5}, ['burst', 'dive', 'fighter']),
  H('kadita', 'Kadita', 'Mage/Assassin', ['Mid', 'Jungle'], {'miya': 3.5, 'layla': 3.5}, ['dive', 'burst', 'magic']),
  H('kagura', 'Kagura', 'Mage', ['Mid'], {'hayabusa': 3.0, 'miya': 3.5}, ['poke', 'burst', 'magic']),
  H('kaja', 'Kaja', 'Support/Fighter', ['Roam'], {'hayabusa': 3.5, 'zhuxin': 2.8, 'fanny': 3.5}, ['cc', 'mobile', 'support']),
  H('kalea', 'Kalea', 'Support/Fighter', ['Roam'], {'miya': 3.0, 'layla': 3.0}, ['support', 'cc']),
  H('karina', 'Karina', 'Assassin', ['Jungle'], {'badang': 2.4, 'miya': 3.5}, ['dive', 'burst']),
  H('karrie', 'Karrie', 'Marksman', ['Gold'], {}, ['tankShred', 'sustained', 'physical']),
  H('khaleed', 'Khaleed', 'Fighter', ['EXP'], {'zilong': 2.5, 'chou': 2.0}, ['tanky', 'sustained', 'fighter']),
  H('khufra', 'Khufra', 'Tank', ['Roam'], {'zhuxin': 2.9, 'fanny': 4.0, 'ling': 4.0, 'hayabusa': 4.0, 'paquito': 3.5}, ['tanky', 'cc', 'antiDive']),
  H('kimmy', 'Kimmy', 'Marksman/Mage', ['Gold', 'Mid'], {'lolita': 3.5}, ['poke', 'magic']),
  H('lancelot', 'Lancelot', 'Assassin', ['Jungle'], {'miya': 3.5, 'layla': 3.5}, ['dive', 'mobile', 'burst']),
  H('lapu', 'Lapu-Lapu', 'Fighter', ['EXP'], {'zilong': 2.5, 'chou': 2.0}, ['sustained', 'fighter']),
  H('layla', 'Layla', 'Marksman', ['Gold'], {}, ['poke', 'sustained', 'physical']),
  H('leomord', 'Leomord', 'Fighter', ['EXP'], {'zilong': 3.0, 'chou': 2.5}, ['burst', 'dive', 'fighter']),
  H('lesley', 'Lesley', 'Marksman/Assassin', ['Gold'], {'masha': 3.0}, ['poke', 'burst', 'physical']),
  H('ling', 'Ling', 'Assassin', ['Jungle'], {'khufra': 4.0, 'miya': 3.5, 'layla': 3.5}, ['dive', 'mobile', 'burst']),
  H('lolita', 'Lolita', 'Support/Tank', ['Roam'], {'cyclops': 9.3, 'harley': 4.0, 'kimmy': 3.5, 'hanabi': 3.8, 'miya': 3.5}, ['support', 'tanky', 'cc']),
  H('lukas', 'Lukas', 'Fighter', ['EXP', 'Jungle'], {'fanny': 3.8, 'zhuxin': 2.7, 'zilong': 2.5}, ['sustained', 'dive', 'fighter']),
  H('lunox', 'Lunox', 'Mage', ['Mid'], {'miya': 3.5, 'layla': 3.5}, ['burst', 'cc', 'magic']),
  H('luoyi', 'Luo Yi', 'Mage', ['Mid'], {'miya': 3.5, 'layla': 3.5}, ['cc', 'magic']),
  H('lylia', 'Lylia', 'Mage', ['Mid'], {'miya': 3.5, 'layla': 3.5}, ['sustained', 'magic']),
  H('marcel', 'Marcel', 'Support/Tank', ['Roam'], {'fanny': 3.0, 'ling': 3.0}, ['support', 'cc', 'tanky']),
  H('martis', 'Martis', 'Fighter', ['EXP'], {'zhuxin': 2.5, 'zilong': 3.0}, ['sustained', 'cc', 'fighter']),
  H('masha', 'Masha', 'Fighter/Tank', ['EXP', 'Roam'], {'eudora': 2.9, 'lesley': 3.0}, ['tanky', 'sustained', 'fighter']),
  H('mathilda', 'Mathilda', 'Support/Assassin', ['Roam'], {'fanny': 3.0, 'ling': 3.0}, ['support', 'mobile', 'cc']),
  H('melissa', 'Melissa', 'Marksman', ['Gold'], {'zhuxin': 3.0, 'paquito': 3.0}, ['sustained', 'physical']),
  H('minotaur', 'Minotaur', 'Tank/Support', ['Roam'], {'miya': 3.5, 'layla': 3.5}, ['healer', 'tanky', 'cc']),
  H('minsitthar', 'Minsitthar', 'Fighter', ['EXP', 'Roam'], {'freya': 4.0, 'fanny': 3.5}, ['cc', 'antiDive', 'fighter']),
  H('miya', 'Miya', 'Marksman', ['Gold'], {}, ['sustained', 'physical']),
  H('moskov', 'Moskov', 'Marksman', ['Gold'], {}, ['sustained', 'physical']),
  H('nana', 'Nana', 'Mage', ['Mid', 'Roam'], {'gloo': 2.8, 'zilong': 3.0}, ['cc', 'control', 'magic']),
  H('natalia', 'Natalia', 'Assassin', ['Jungle'], {'xavier': 4.2, 'nolan': 3.5, 'miya': 4.0, 'layla': 4.0}, ['dive', 'silence', 'burst']),
  H('natan', 'Natan', 'Marksman', ['Gold'], {'sun': 6.0, 'joy': 4.5}, ['sustained', 'physical']),
  H('nolan', 'Nolan', 'Assassin', ['Jungle'], {'saber': 3.7, 'natalia': 3.5, 'miya': 3.5}, ['dive', 'burst']),
  H('novaria', 'Novaria', 'Mage', ['Mid'], {'miya': 3.5, 'layla': 3.5}, ['poke', 'magic']),
  H('obsidia', 'Obsidia', 'Marksman', ['Gold'], {'baxia': 4.3}, ['sustained', 'physical']),
  H('odette', 'Odette', 'Mage', ['Mid'], {'zhuxin': 3.0, 'miya': 3.5, 'layla': 3.5}, ['burst', 'magic']),
  H('paquito', 'Paquito', 'Fighter/Assassin', ['EXP', 'Jungle'], {'khufra': 3.5, 'melissa': 3.0, 'zilong': 3.0}, ['burst', 'dive', 'fighter']),
  H('pharsa', 'Pharsa', 'Mage', ['Mid'], {'miya': 3.5, 'layla': 3.5}, ['poke', 'magic']),
  H('phoveus', 'Phoveus', 'Fighter', ['EXP'], {'wanwan': 7.9, 'freya': 3.5, 'benedetta': 3.4, 'hayabusa': 3.5}, ['antiDive', 'tanky', 'fighter']),
  H('popol', 'Popol and Kupa', 'Marksman', ['Gold'], {'hayabusa': 3.5, 'zhuxin': 3.0}, ['sustained', 'physical']),
  H('rafaela', 'Rafaela', 'Support', ['Roam'], {'fanny': 3.0, 'ling': 3.0}, ['healer', 'support']),
  H('roger', 'Roger', 'Fighter/Marksman', ['EXP', 'Gold'], {'zilong': 2.5, 'chou': 2.0}, ['sustained', 'fighter']),
  H('ruby', 'Ruby', 'Fighter', ['EXP'], {'sun': 3.6, 'zilong': 2.5, 'chou': 2.0}, ['tanky', 'cc', 'sustain', 'fighter']),
  H('saber', 'Saber', 'Assassin', ['Jungle'], {'nolan': 3.7, 'zhuxin': 4.2, 'hayabusa': 4.5, 'balmond': 3.5, 'miya': 4.0, 'sun': 3.5, 'fanny': 4.0}, ['dive', 'burst']),
  H('selena', 'Selena', 'Assassin/Mage', ['Jungle', 'Mid', 'Roam'], {'miya': 3.5, 'layla': 3.5}, ['dive', 'cc', 'magic']),
  H('silvanna', 'Silvanna', 'Fighter', ['EXP'], {'zilong': 2.5, 'chou': 2.0}, ['cc', 'fighter']),
  H('sora', 'Sora', 'Fighter/Assassin', ['EXP'], {'zilong': 3.0, 'chou': 2.5}, ['burst', 'dive', 'fighter']),
  H('sun', 'Sun', 'Fighter', ['EXP', 'Jungle'], {'gloo': 5.0, 'natan': 6.0, 'joy': 4.5, 'ruby': 3.6}, ['sustained', 'split', 'fighter']),
  H('suyou', 'Suyou', 'Assassin/Fighter', ['Jungle', 'EXP'], {'harith': 1.9, 'harley': 1.6, 'miya': 3.5}, ['dive', 'burst', 'fighter']),
  H('terizla', 'Terizla', 'Fighter', ['EXP'], {'xborg': 4.3, 'zilong': 3.0, 'chou': 2.5}, ['tanky', 'cc', 'fighter']),
  H('thamus', 'Thamuz', 'Fighter', ['EXP'], {'dyrroth': 1.9, 'zilong': 2.5}, ['sustain', 'healer', 'fighter']),
  H('tigreal', 'Tigreal', 'Tank', ['Roam'], {'miya': 3.5, 'layla': 3.5}, ['cc', 'engage', 'tanky']),
  H('uranus', 'Uranus', 'Tank', ['Roam', 'EXP'], {'miya': 3.0, 'layla': 3.0}, ['healer', 'tanky']),
  H('vale', 'Vale', 'Mage', ['Mid'], {'miya': 3.5, 'layla': 3.5}, ['poke', 'burst', 'magic']),
  H('valentina', 'Valentina', 'Mage', ['Mid'], {'zetian': 2.5, 'miya': 3.5}, ['burst', 'cc', 'magic']),
  H('valir', 'Valir', 'Mage', ['Mid'], {'fredrinn': 4.4, 'zhuxin': 3.0, 'miya': 3.5}, ['sustained', 'poke', 'magic']),
  H('vexana', 'Vexana', 'Mage', ['Mid'], {'miya': 3.5, 'layla': 3.5}, ['cc', 'magic']),
  H('wanwan', 'Wanwan', 'Marksman', ['Gold'], {'phoveus': 7.9}, ['sustained', 'physical']),
  H('xavier', 'Xavier', 'Mage', ['Mid'], {'natalia': 4.2, 'helcurt': 2.9, 'miya': 3.5}, ['poke', 'burst', 'magic']),
  H('xborg', 'X.Borg', 'Fighter', ['EXP'], {'terizla': 4.3, 'zilong': 2.5}, ['tankShred', 'fighter']),
  H('yisun', 'Yi Sun-shin', 'Assassin/Marksman', ['Jungle', 'Gold'], {'fanny': 3.8, 'miya': 3.5, 'layla': 3.5}, ['dive', 'mobile', 'physical']),
  H('yin', 'Yin', 'Assassin/Fighter', ['Jungle', 'EXP'], {'hayabusa': 3.5, 'miya': 3.5, 'layla': 3.5}, ['dive', 'burst', 'fighter']),
  H('yuzhong', 'Yu Zhong', 'Fighter', ['EXP'], {'zilong': 3.0, 'chou': 2.5}, ['tanky', 'sustained', 'fighter']),
  H('yve', 'Yve', 'Mage', ['Mid'], {'zhuxin': 3.2, 'miya': 3.5, 'layla': 3.5}, ['poke', 'cc', 'magic']),
  H('zetian', 'Zetian', 'Mage', ['Mid'], {'harith': 2.0, 'valentina': 2.5, 'miya': 3.5}, ['burst', 'magic']),
  H('zhask', 'Zhask', 'Mage', ['Mid'], {'hayabusa': 3.0, 'zhuxin': 5.0}, ['sustained', 'magic']),
  H('zhuxin', 'Zhuxin', 'Mage', ['Mid'], {'miya': 5.0, 'layla': 5.0, 'nana': 5.0, 'zhask': 5.0, 'clint': 5.0, 'arlott': 3.5, 'saber': 4.2, 'melissa': 3.0, 'yve': 3.2, 'faramis': 3.0, 'odette': 3.0}, ['cc', 'control', 'magic']),
  H('zilong', 'Zilong', 'Fighter', ['EXP', 'Jungle'], {'miya': 5.0, 'fanny': 5.0, 'gord': 5.0, 'layla': 5.0, 'karrie': 5.0}, ['tanky', 'cc', 'fighter']),
];

final Map<String, MlHero> _hMap = {for (final h in heroes) h.id: h};
MlHero heroOf(String id) => _hMap[id] ?? heroes.first;

// ============ 29 COUNTER ITEMS ============

Item I(String id, String name, List<String> roles, List<String> cTags, String note) =>
    Item(id, name, roles, cTags, note);

final List<Item> items = [
  I('seahalberd', 'Sea Halberd', ['Marksman', 'Fighter', 'Assassin'], ['healer', 'sustain'], 'Anti-heal physical'),
  I('necklace', 'Necklace of Durance', ['Mage', 'Support'], ['healer', 'sustain'], 'Anti-heal magic'),
  I('dominance', 'Dominance Ice', ['Tank', 'Support', 'Fighter'], ['healer', 'sustain', 'physical'], 'Anti-heal + slow'),
  I('blade', 'Blade Armor', ['Tank', 'Fighter'], ['physical', 'sustained'], 'Reflect physical'),
  I('antique', 'Antique Cuirass', ['Tank', 'Fighter', 'Assassin'], ['physical', 'burst'], 'Reduce physical'),
  I('athena', 'Athena\'s Shield', ['Tank', 'Fighter', 'Support'], ['magic', 'burst'], 'Shield vs magic'),
  I('radiant', 'Radiant Armor', ['Tank', 'Fighter'], ['magic', 'sustained'], 'Anti-magic sustain'),
  I('twilight', 'Twilight Armor', ['Tank', 'Fighter'], ['physical', 'burst'], 'HP + damage cap'),
  I('immortality', 'Immortality', ['All'], ['dive', 'burst'], 'Revive once'),
  I('winter', 'Winter Truncheon', ['Mage', 'Marksman'], ['dive', 'burst'], 'Freeze to survive'),
  I('rosegold', 'Rose Gold Meteor', ['Marksman', 'Fighter', 'Assassin'], ['magic', 'burst'], 'Shield + lifesteal'),
  I('queens', 'Queen\'s Wings', ['Fighter', 'Assassin', 'Marksman'], ['burst', 'dive'], 'Damage reduction low HP'),
  I('divine', 'Divine Glaive', ['Mage'], ['tanky', 'tankShred'], 'Magic pen vs tanks'),
  I('dhs', 'Demon Hunter Sword', ['Marksman', 'Fighter'], ['tanky', 'tankShred'], 'Anti-tank physical'),
  I('malefic', 'Malefic Roar', ['Marksman', 'Fighter', 'Assassin'], ['tanky', 'tankShred'], 'Physical pen'),
  I('tough', 'Tough Boots', ['All'], ['cc', 'magic'], 'Anti-CC + magic'),
  I('swift', 'Swift Boots', ['Marksman', 'Fighter'], ['physical', 'sustained'], 'Attack speed'),
  I('magic', 'Magic Shoes', ['Mage', 'Support'], ['magic', 'poke'], 'CDR magic'),
  I('waraxe', 'War Axe', ['Fighter'], ['tanky', 'sustained'], 'True damage stacking'),
  I('endless', 'Endless Battle', ['Fighter', 'Assassin', 'Marksman'], ['sustained', 'tanky'], 'True damage + heal'),
  I('heptaseas', 'Blade of the Heptaseas', ['Assassin'], ['burst', 'poke'], 'Ambush damage'),
  I('berserker', 'Berserker\'s Fury', ['Marksman', 'Fighter'], ['sustained', 'physical'], 'Crit amp'),
  I('golden', 'Golden Staff', ['Marksman'], ['tankShred', 'sustained'], 'High DPS no crit'),
  I('holycrystal', 'Holy Crystal', ['Mage'], ['burst', 'magic'], 'Max magic damage'),
  I('lightning', 'Lightning Truncheon', ['Mage'], ['poke', 'burst'], 'Chain lightning'),
  I('clock', 'Clock of Destiny', ['Mage'], ['sustained', 'magic'], 'Stack HP+AP'),
  I('bloodwings', 'Blood Wings', ['Mage'], ['burst', 'magic'], 'AP + shield'),
  I('enchanted', 'Enchanted Talisman', ['Mage', 'Support'], ['poke', 'cc'], 'Mana regen + CDR'),
  I('wind', 'Wind of Nature', ['Marksman'], ['physical', 'burst'], 'Physical immunity active'),
];

// ============ ROLE MATRIX ============

double _roleEdge(String a, String b) {
  if (a == b) return 0.0;
  const r = <String, Map<String, double>>{
    'Assassin': {'Marksman': 5.0, 'Mage': 4.0, 'Support': 3.0, 'Tank': -4.0, 'Fighter': -2.0},
    'Tank': {'Assassin': 4.0, 'Marksman': -3.0, 'Fighter': 2.0, 'Mage': 0.0, 'Support': 0.0},
    'Fighter': {'Assassin': 2.0, 'Marksman': 0.0, 'Mage': 1.0, 'Tank': -2.0, 'Support': 0.0},
    'Marksman': {'Assassin': -5.0, 'Tank': 3.0, 'Mage': 1.0, 'Fighter': 0.0, 'Support': 0.0},
    'Mage': {'Assassin': -4.0, 'Tank': 0.0, 'Marksman': -1.0, 'Fighter': -1.0, 'Support': 0.0},
    'Support': {'Assassin': -3.0, 'Tank': 0.0, 'Marksman': 0.0, 'Mage': 0.0, 'Fighter': 0.0},
  };
  return r[a]?[b] ?? 0.0;
}

double _roleMatchup(String a, String b) {
  final ar = a.split('/').map((e) => e.trim()).toList();
  final br = b.split('/').map((e) => e.trim()).toList();
  double sum = 0.0;
  int n = 0;
  for (final x in ar) {
    for (final y in br) {
      if (x != y) {
        sum += _roleEdge(x, y);
        n++;
      }
    }
  }
  return n == 0 ? 0.0 : sum / n;
}

double matchup(MlHero a, MlHero b) {
  if (a.id == b.id) return 0.0;
  final e = a.counters[b.id];
  if (e != null) return e;
  final r = b.counters[a.id];
  if (r != null) return -r;
  return _roleMatchup(a.role, b.role);
}

// ============ AI FORECAST & ANTI-PICK ============

class EnemyForecast {
  final MlHero hero;
  final int needCount;
  final String lane;
  final double prob;
  EnemyForecast(this.hero, this.needCount, this.lane, this.prob);
}

List<EnemyForecast> forecastEnemyFinal(DraftState state) {
  final current = state.enemyPicks.map(heroOf).toList();
  final taken = {...state.allyPicks, ...state.enemyPicks, ...state.allBans};
  final predicted = [...current];

  final missingLanes = <String>[];
  final filled = <String>{};
  for (final h in predicted) filled.addAll(h.lanes);
  for (final lane in ['Jungle', 'Mid', 'Gold', 'EXP', 'Roam']) {
    if (!filled.contains(lane)) missingLanes.add(lane);
  }

  final forecasts = <EnemyForecast>[];
  final usedIds = {...taken, ...predicted.map((e) => e.id)};

  for (final need in missingLanes) {
    final pool = heroes.where((h) =>
      !usedIds.contains(h.id) && h.lanes.contains(need)
    ).toList();

    if (pool.isEmpty) continue;
    pool.sort((a, b) {
      final sa = a.counters.values.fold(0.0, (s, v) => s + v);
      final sb = b.counters.values.fold(0.0, (s, v) => s + v);
      return sb.compareTo(sa);
    });
    final top = pool.first;
    usedIds.add(top.id);
    predicted.add(top);

    final prob = pool.length <= 3 ? 0.5 : (pool.length <= 10 ? 0.3 : 0.15);
    forecasts.add(EnemyForecast(top, pool.length, need, prob));
  }

  while (predicted.length < 5) {
    final rest = heroes.where((h) => !usedIds.contains(h.id)).toList();
    if (rest.isEmpty) break;
    final top = rest.first;
    usedIds.add(top.id);
    predicted.add(top);
    forecasts.add(EnemyForecast(top, rest.length, 'Any', 0.05));
  }

  forecasts.sort((a, b) => b.prob.compareTo(a.prob));
  return forecasts;
}

List<MlHero> predictEnemyFinalHeroes(DraftState state) {
  final forecasts = forecastEnemyFinal(state);
  final result = <MlHero>[...state.enemyPicks.map(heroOf)];
  for (final f in forecasts) {
    if (result.length < 5) result.add(f.hero);
  }
  return result.take(5).toList();
}

double deterministicPickScore(DraftState state, MlHero candidate) {
  final enemies = predictEnemyFinalHeroes(state);
  if (enemies.isEmpty) return 0.0;

  double advantageSum = 0.0;
  double disadvantageSum = 0.0;
  int counterCount = 0;

  for (final e in enemies) {
    final m = matchup(candidate, e);
    if (m > 0) {
      advantageSum += m * 10.0;
      counterCount++;
    } else if (m < 0) {
      disadvantageSum += m.abs() * 8.0;
    }
  }

  double pct = enemies.isNotEmpty ? (advantageSum / enemies.length) : 0.0;
  pct -= disadvantageSum / enemies.length;

  if (!candidate.lanes.contains(state.lane)) pct *= 0.2;

  final allies = state.allyPicks.map(heroOf).toList();
  if (!allies.any((a) => a.role.contains('Tank')) && candidate.role.contains('Tank')) pct += 10.0;
  if (!allies.any((a) => a.role.contains('Support')) && candidate.role.contains('Support')) pct += 10.0;
  if (!allies.any((a) => a.role.contains('Marksman')) && candidate.role.contains('Marksman')) pct += 7.0;
  if (!allies.any((a) => a.role.contains('Mage')) && candidate.role.contains('Mage')) pct += 7.0;

  if (counterCount >= 2) pct += counterCount * 5.0;

  return pct.clamp(0.0, 100.0).toDouble();
}

class HeroSuggestion {
  final MlHero hero;
  final double score;
  final List<String> antiReasons;
  final List<String> counteredReasons;
  HeroSuggestion(this.hero, this.score, this.antiReasons, this.counteredReasons);
}

List<HeroSuggestion> suggestHeroes(DraftState state) {
  if (state.enemyPicks.isEmpty) return [];
  final enemies = predictEnemyFinalHeroes(state);
  final taken = {...state.allyPicks, ...state.allBans, ...state.enemyPicks};

  final out = <HeroSuggestion>[];
  for (final h in heroes) {
    if (taken.contains(h.id)) continue;
    final score = deterministicPickScore(state, h);
    if (score <= 0.0) continue;

    final anti = <String>[];
    final countered = <String>[];
    for (final e in enemies) {
      final m = matchup(h, e);
      if (m > 0) anti.add('${e.name}: +${m.toStringAsFixed(1)} pp');
      if (m < 0) countered.add('${e.name}: ${m.toStringAsFixed(1)} pp (disadvantage)');
    }
    out.add(HeroSuggestion(h, score, anti.take(4).toList(), countered.take(3).toList()));
  }
  out.sort((a, b) => b.score.compareTo(a.score));
  return out;
}

// ============ SPELL RECOMMENDER ============

BattleSpell recommendSpell(MlHero pick, List<MlHero> enemies) {
  if (pick.lanes.contains('Jungle')) return spellById('ret_flame');

  final ccCount = enemies.where((e) => e.tags.contains('cc')).length;
  final diveCount = enemies.where((e) => e.tags.contains('dive')).length;
  final pokeCount = enemies.where((e) => e.tags.contains('poke')).length;
  final healCount = enemies.where((e) => e.tags.contains('healer')).length;
  final tankCount = enemies.where((e) => e.role.contains('Tank')).length;
  final stunHeavy = ccCount >= 2;

  if (pick.role.contains('Support')) {
    if (healCount >= 1) return spellById('revitalize');
    return spellById('aegis');
  }
  if (pick.role.contains('Tank')) {
    if (stunHeavy) return spellById('purify');
    if (ccCount >= 2) return spellById('petrify');
    return spellById('vengeance');
  }
  if (pick.role.contains('Mage')) {
    if (stunHeavy) return spellById('purify');
    if (pokeCount >= 2) return spellById('flameshot');
    return spellById('flicker');
  }
  if (pick.role.contains('Marksman')) {
    if (stunHeavy) return spellById('purify');
    if (diveCount >= 2) return spellById('flicker');
    return spellById('inspire');
  }
  if (pick.role.contains('Assassin')) return spellById('execute');
  if (pick.role.contains('Fighter')) {
    if (stunHeavy) return spellById('purify');
    if (tankCount >= 2) return spellById('vengeance');
    return spellById('flicker');
  }
  return spellById('flicker');
}

// ============ MONTE CARLO BUILD ============

class BuildResult {
  final Item item;
  final double needProb;
  final double ciLow, ciHigh;
  final String reason;
  BuildResult(this.item, this.needProb, this.ciLow, this.ciHigh, this.reason);
}

class BuildAnalysis {
  final MlHero pick;
  final int trials;
  final List<BuildResult> items;
  final Map<String, double> threatProfile;
  final BattleSpell recommendedSpell;
  BuildAnalysis(this.pick, this.trials, this.items, this.threatProfile, this.recommendedSpell);
}

Future<BuildAnalysis> analyzeBuild(DraftState state, MlHero pick, {int trials = 10000}) async {
  final enemies = state.enemyPicks.map(heroOf).toList();
  final taken = {...state.allyPicks, ...state.enemyPicks, ...state.allBans, pick.id};
  final available = heroes.where((h) => !taken.contains(h.id)).toList();
  final recSpell = recommendSpell(pick, enemies);

  if (available.isEmpty || enemies.isEmpty) {
    return BuildAnalysis(pick, trials, [], {}, recSpell);
  }

  final itemCounts = <String, int>{};
  final threatCounts = <String, int>{
    'healer': 0, 'tanky': 0, 'magic': 0, 'physical': 0,
    'dive': 0, 'cc': 0, 'burst': 0, 'sustained': 0, 'poke': 0,
  };

  final rng = math.Random(42);

  for (int t = 0; t < trials; t++) {
    final enemyTeam = [...enemies];
    final localPool = List<MlHero>.from(available);

    while (enemyTeam.length < 5 && localPool.isNotEmpty) {
      final weights = localPool.map((h) {
        double w = 0.5 + h.counters.values.fold(0.0, (s, v) => s + v) * 0.05;
        if (!enemyTeam.any((e) => e.role.contains('Tank')) && h.role.contains('Tank')) w += 0.3;
        if (!enemyTeam.any((e) => e.role.contains('Support')) && h.role.contains('Support')) w += 0.25;
        if (!enemyTeam.any((e) => e.role.contains('Marksman')) && h.role.contains('Marksman')) w += 0.2;
        if (!enemyTeam.any((e) => e.role.contains('Mage')) && h.role.contains('Mage')) w += 0.2;
        return w;
      }).toList();

      final total = weights.reduce((a, b) => a + b);
      double r = rng.nextDouble() * total;
      int idx = 0;
      for (int i = 0; i < weights.length; i++) {
        r -= weights[i];
        if (r <= 0) { idx = i; break; }
      }
      enemyTeam.add(localPool.removeAt(idx));
    }

    for (final e in enemyTeam) {
      for (final tag in e.tags) {
        if (threatCounts.containsKey(tag)) threatCounts[tag] = threatCounts[tag]! + 1;
      }
    }

    final needed = <String>{};
    for (final item in items) {
      final roleOK = item.forRoles.contains('All') ||
          item.forRoles.any((r) => pick.role.contains(r));
      if (!roleOK) continue;

      int matches = 0;
      for (final e in enemyTeam) {
        for (final tag in item.countersTags) {
          if (e.tags.contains(tag)) { matches++; break; }
        }
      }
      if (matches >= 2) needed.add(item.id);
    }
    for (final id in needed) itemCounts[id] = (itemCounts[id] ?? 0) + 1;

    if (t > 0 && t % 1000 == 0) await Future.delayed(Duration.zero);
  }

  final results = <BuildResult>[];
  for (final item in items) {
    final roleOK = item.forRoles.contains('All') ||
        item.forRoles.any((r) => pick.role.contains(r));
    if (!roleOK) continue;

    final count = itemCounts[item.id] ?? 0;
    final double prob = count / trials;
    final double se = math.sqrt(prob * (1.0 - prob) / trials);
    final double ciLow = (prob - 1.96 * se).clamp(0.0, 1.0).toDouble();
    final double ciHigh = (prob + 1.96 * se).clamp(0.0, 1.0).toDouble();
    results.add(BuildResult(item, prob, ciLow, ciHigh, item.note));
  }
  results.sort((a, b) => b.needProb.compareTo(a.needProb));

  final profile = <String, double>{};
  for (final e in threatCounts.entries) profile[e.key] = e.value / (trials * 5);

  return BuildAnalysis(pick, trials, results, profile, recSpell);
}

// ============ UI HELPERS ============

Color _roleColor(String role) {
  if (role.contains('Tank')) return const Color(0xFF3F51B5);
  if (role.contains('Mage')) return const Color(0xFF9C27B0);
  if (role.contains('Marksman')) return const Color(0xFFFF9800);
  if (role.contains('Assassin')) return const Color(0xFFF44336);
  if (role.contains('Support')) return const Color(0xFF4CAF50);
  if (role.contains('Fighter')) return const Color(0xFF795548);
  return const Color(0xFF607D8B);
}

String _roleHex(String role) {
  if (role.contains('Tank')) return '3F51B5';
  if (role.contains('Mage')) return '9C27B0';
  if (role.contains('Marksman')) return 'FF9800';
  if (role.contains('Assassin')) return 'F44336';
  if (role.contains('Support')) return '4CAF50';
  if (role.contains('Fighter')) return '795548';
  return '607D8B';
}

String _heroInitials(String name) {
  final parts = name.split(RegExp(r'[^A-Za-z]+')).where((s) => s.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  return parts.take(2).map((w) => w[0].toUpperCase()).join();
}

Widget heroAvatar(MlHero h, {double size = 48, bool disabled = false}) {
  final bg = _roleHex(h.role);
  final initials = _heroInitials(h.name);
  return ClipOval(
    child: Stack(
      children: [
        Image.network(
          'https://ui-avatars.com/api/?name=${Uri.encodeComponent(initials)}&background=$bg&color=fff&bold=true&size=${(size * 2).toInt()}',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: size,
            height: size,
            color: _roleColor(h.role),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: size * 0.36),
            ),
          ),
        ),
        if (disabled)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.redAccent, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.block, color: Colors.redAccent, size: size * 0.5),
            ),
          ),
      ],
    ),
  );
}

Widget itemChip(Item item, {double size = 40}) {
  final initials = item.name.split(' ').take(2).map((w) => w.isEmpty ? '' : w[0].toUpperCase()).join();
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: const Color(0xFF2A3050),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.3)),
    ),
    alignment: Alignment.center,
    child: Text(
      initials,
      style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: size * 0.35),
    ),
  );
}

Widget spellChip(BattleSpell s, {double size = 40}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: const Color(0xFF2A3050),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.4)),
    ),
    alignment: Alignment.center,
    child: Text(s.emoji, style: TextStyle(fontSize: size * 0.5)),
  );
}

// ============ APP ============

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ML Anti-Pick AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0F1A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6C63FF),
          secondary: Color(0xFFFFAB40),
          surface: Color(0xFF151A2E),
          onPrimary: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B0F1A),
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  DraftState _draft = DraftState();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('draft_v5');
    if (raw != null) setState(() => _draft = DraftState.fromJson(jsonDecode(raw)));
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('draft_v5', jsonEncode(_draft.toJson()));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      SetupTab(draft: _draft, onChanged: (d) { setState(() => _draft = d); _save(); }),
      BanPickTab(draft: _draft, onChanged: (d) { setState(() => _draft = d); _save(); }),
      AITab(draft: _draft),
      BuildTab(draft: _draft),
    ];

    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.tune), label: 'Setup'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'Draft'),
          NavigationDestination(icon: Icon(Icons.psychology), label: 'AI'),
          NavigationDestination(icon: Icon(Icons.build), label: 'Build'),
        ],
      ),
    );
  }
}

// ============ SETUP TAB ============

class SetupTab extends StatelessWidget {
  final DraftState draft;
  final ValueChanged<DraftState> onChanged;
  const SetupTab({super.key, required this.draft, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text('Rank', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _bigCard('Epic', '3 bans per team', draft.rank == 'Epic', () {
                draft.rank = 'Epic';
                onChanged(draft);
              }),
              const SizedBox(height: 12),
              _bigCard('Legend', '4 bans per team', draft.rank == 'Legend', () {
                draft.rank = 'Legend';
                onChanged(draft);
              }),
              const SizedBox(height: 12),
              _bigCard('Mythic+', '5 bans per team', draft.rank == 'Mythic+', () {
                draft.rank = 'Mythic+';
                onChanged(draft);
              }),
              const SizedBox(height: 32),
              const Text('Your Team', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _bigCard('Blue', 'First pick', draft.team == 'Blue', () {
                    draft.team = 'Blue';
                    onChanged(draft);
                  })),
                  const SizedBox(width: 12),
                  Expanded(child: _bigCard('Red', 'Second pick', draft.team == 'Red', () {
                    draft.team = 'Red';
                    onChanged(draft);
                  })),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bigCard(String title, String subtitle, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6C63FF).withValues(alpha: 0.3) : const Color(0xFF151A2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFF6C63FF) : Colors.white24,
            width: selected ? 2.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: selected ? Colors.white : Colors.white70)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.white60)),
          ],
        ),
      ),
    );
  }
}

// ============ BAN/PICK TAB ============

class BanPickTab extends StatefulWidget {
  final DraftState draft;
  final ValueChanged<DraftState> onChanged;
  const BanPickTab({super.key, required this.draft, required this.onChanged});

  @override
  State<BanPickTab> createState() => _BanPickTabState();
}

class _BanPickTabState extends State<BanPickTab> {
  String _mode = 'allyBan';
  String _search = '';

  List<String> get _currentList {
    switch (_mode) {
      case 'allyBan': return widget.draft.allyBans;
      case 'enemyBan': return widget.draft.enemyBans;
      case 'allyPick': return widget.draft.allyPicks;
      default: return widget.draft.enemyPicks;
    }
  }

  bool get _isBanMode => _mode == 'allyBan' || _mode == 'enemyBan';

  void _add(String id) {
    final d = widget.draft;
    if (_mode == 'allyBan') {
      if (d.allyBans.length >= d.bansPerTeam) {
        _snack('Blue ban slots full (${d.bansPerTeam})');
        return;
      }
      if (d.allyBans.contains(id)) return;
      d.allyBans.add(id);
      d.allyPicks.remove(id);
      d.enemyPicks.remove(id);
    } else if (_mode == 'enemyBan') {
      if (d.enemyBans.length >= d.bansPerTeam) {
        _snack('Red ban slots full (${d.bansPerTeam})');
        return;
      }
      if (d.enemyBans.contains(id)) return;
      d.enemyBans.add(id);
      d.allyPicks.remove(id);
      d.enemyPicks.remove(id);
    } else if (_mode == 'allyPick') {
      if (d.allBans.contains(id)) {
        _snack('This hero is banned');
        return;
      }
      if (d.allPicks.contains(id)) return;
      if (d.allyPicks.length >= 5) return;
      d.allyPicks.add(id);
    } else if (_mode == 'enemyPick') {
      if (d.allBans.contains(id)) {
        _snack('This hero is banned');
        return;
      }
      if (d.allPicks.contains(id)) return;
      if (d.enemyPicks.length >= 5) return;
      d.enemyPicks.add(id);
    }
    widget.onChanged(d);
    setState(() {});
  }

  void _remove(String id) {
    _currentList.remove(id);
    widget.onChanged(widget.draft);
    setState(() {});
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _phaseText() {
    final d = widget.draft;
    final blueBansDone = d.allyBans.length >= d.bansPerTeam;
    final redBansDone = d.enemyBans.length >= d.bansPerTeam;
    if (!blueBansDone || !redBansDone) return 'FIRST BAN PHASE';
    return 'PICK PHASE';
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    final banLimit = d.bansPerTeam;

    final excludedForGrid = <String>{};
    if (_isBanMode) {
      excludedForGrid.addAll(_currentList);
      excludedForGrid.addAll(d.allyPicks);
      excludedForGrid.addAll(d.enemyPicks);
    } else {
      excludedForGrid.addAll(d.allBans);
      excludedForGrid.addAll(d.allPicks);
    }

    final filtered = heroes.where((h) =>
      !excludedForGrid.contains(h.id) &&
      h.name.toLowerCase().contains(_search.toLowerCase())
    ).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Draft'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Text('${d.rank} • ${d.team}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF10162A),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: List.generate(banLimit, (i) {
                      final has = i < d.allyBans.length;
                      return Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: _banSlot(
                          has ? heroOf(d.allyBans[i]) : null,
                          Colors.cyanAccent,
                          () { if (has) _remove(d.allyBans[i]); },
                        ),
                      );
                    }),
                  ),
                ),
                Column(
                  children: [
                    Text(_phaseText(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amberAccent)),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B2340),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text('${d.allyBans.length}/$banLimit - ${d.enemyBans.length}/$banLimit',
                          style: const TextStyle(fontSize: 9, color: Colors.white70)),
                    ),
                  ],
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: List.generate(banLimit, (i) {
                      final has = i < d.enemyBans.length;
                      return Padding(
                        padding: const EdgeInsets.only(left: 3),
                        child: _banSlot(
                          has ? heroOf(d.enemyBans[i]) : null,
                          Colors.redAccent,
                          () { if (has) _remove(d.enemyBans[i]); },
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            color: const Color(0xFF0E1324),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('BLUE TEAM', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                      const SizedBox(height: 4),
                      ...List.generate(5, (i) {
                        final has = i < d.allyPicks.length;
                        return _pickSlot(
                          has ? heroOf(d.allyPicks[i]) : null,
                          Colors.cyanAccent,
                          () { if (has) _remove(d.allyPicks[i]); },
                        );
                      }),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    children: [
                      const SizedBox(height: 14),
                      const Text('VS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.amberAccent)),
                      const SizedBox(height: 6),
                      const Text('Lane', style: TextStyle(fontSize: 9, color: Colors.white60)),
                      const SizedBox(height: 4),
                      ...['Jungle', 'EXP', 'Gold', 'Mid', 'Roam'].map((l) =>
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: InkWell(
                            onTap: () {
                              widget.draft.lane = l;
                              widget.onChanged(widget.draft);
                              setState(() {});
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: d.lane == l ? const Color(0xFF6C63FF) : const Color(0xFF151A2E),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(l, style: const TextStyle(fontSize: 8, color: Colors.white)),
                            ),
                          ),
                        )
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('RED TEAM', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                      const SizedBox(height: 4),
                      ...List.generate(5, (i) {
                        final has = i < d.enemyPicks.length;
                        return _pickSlot(
                          has ? heroOf(d.enemyPicks[i]) : null,
                          Colors.redAccent,
                          () { if (has) _remove(d.enemyPicks[i]); },
                          alignRight: true,
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              children: [
                _modeBtn('Blue Ban', 'allyBan', '${d.allyBans.length}/$banLimit', Colors.cyanAccent),
                _modeBtn('Red Ban', 'enemyBan', '${d.enemyBans.length}/$banLimit', Colors.redAccent),
                _modeBtn('Blue Pick', 'allyPick', '${d.allyPicks.length}/5', Colors.cyanAccent),
                _modeBtn('Red Pick', 'enemyPick', '${d.enemyPicks.length}/5', Colors.redAccent),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search hero...',
                prefixIcon: const Icon(Icons.search, size: 18),
                filled: true,
                fillColor: const Color(0xFF151A2E),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(6),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 0.72,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final h = filtered[i];
                final bannedByOther = _isBanMode &&
                    ((_mode == 'allyBan' && d.enemyBans.contains(h.id)) ||
                     (_mode == 'enemyBan' && d.allyBans.contains(h.id)));
                return InkWell(
                  onTap: () => _add(h.id),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF151A2E),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: bannedByOther
                            ? Colors.redAccent
                            : _roleColor(h.role).withValues(alpha: 0.5),
                        width: bannedByOther ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        heroAvatar(h, size: 40, disabled: bannedByOther),
                        const SizedBox(height: 3),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Text(
                            h.name,
                            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _banSlot(MlHero? h, Color borderColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF151A2E),
          border: Border.all(color: h != null ? borderColor : Colors.white24, width: 1.2),
        ),
        child: h != null
            ? ClipOval(child: heroAvatar(h, size: 24, disabled: true))
            : const Icon(Icons.block, size: 12, color: Colors.white24),
      ),
    );
  }

  Widget _pickSlot(MlHero? h, Color color, VoidCallback onTap, {bool alignRight = false}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 32,
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF151A2E),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: h != null ? color.withValues(alpha: 0.7) : Colors.white12),
        ),
        child: Row(
          mainAxisAlignment: alignRight ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!alignRight) ...[
              if (h != null) heroAvatar(h, size: 22) else const Icon(Icons.person_outline, size: 16, color: Colors.white24),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  h?.name ?? 'Empty',
                  style: TextStyle(fontSize: 9, color: h != null ? Colors.white : Colors.white38),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ] else ...[
              Expanded(
                child: Text(
                  h?.name ?? 'Empty',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 9, color: h != null ? Colors.white : Colors.white38),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              if (h != null) heroAvatar(h, size: 22) else const Icon(Icons.person_outline, size: 16, color: Colors.white24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _modeBtn(String label, String mode, String count, Color color) {
    final sel = _mode == mode;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: InkWell(
          onTap: () => setState(() => _mode = mode),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: BoxDecoration(
              color: sel ? color.withValues(alpha: 0.25) : const Color(0xFF151A2E),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: sel ? color : Colors.white12),
            ),
            alignment: Alignment.center,
            child: Column(
              children: [
                Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: sel ? Colors.white : Colors.white70)),
                Text(count, style: TextStyle(fontSize: 8, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============ AI TAB ============

class AITab extends StatelessWidget {
  final DraftState draft;
  const AITab({super.key, required this.draft});

  @override
  Widget build(BuildContext context) {
    if (draft.enemyPicks.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('AI Forecast')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Add enemy picks in Draft tab.\n\nAI is deterministic — no error.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final suggestions = suggestHeroes(draft);
    final forecasts = forecastEnemyFinal(draft);
    final predicted = predictEnemyFinalHeroes(draft);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Forecast (Exact)')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            color: const Color(0xFF1B2340),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('AI Enemy Forecast (Deterministic)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.amberAccent)),
                  const SizedBox(height: 6),
                  const Text('Enemy final team prediction:', style: TextStyle(fontSize: 11)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: predicted.map((h) => Chip(
                      avatar: heroAvatar(h, size: 20),
                      label: Text(h.name, style: const TextStyle(fontSize: 11)),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    )).toList(),
                  ),
                  if (forecasts.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text('Top predicted remaining picks:', style: TextStyle(fontSize: 10, color: Colors.white60)),
                    const SizedBox(height: 4),
                    ...forecasts.take(3).map((f) => Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        children: [
                          heroAvatar(f.hero, size: 18),
                          const SizedBox(width: 6),
                          Expanded(child: Text('${f.hero.name} (${f.lane})', style: const TextStyle(fontSize: 11))),
                          Text('%${(f.prob * 100).toStringAsFixed(0)}', style: const TextStyle(fontSize: 10, color: Colors.amberAccent)),
                        ],
                      ),
                    )),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Recommended Picks for your lane (anti %):',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...suggestions.take(10).map((s) => _card(s)),
        ],
      ),
    );
  }

  Widget _card(HeroSuggestion s) {
    final pct = s.score.toStringAsFixed(0);
    final color = s.score >= 60 ? Colors.greenAccent : s.score >= 30 ? Colors.amber : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                heroAvatar(s.hero, size: 48),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.hero.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('${s.hero.role} • ${s.hero.lanes.join(", ")}',
                          style: const TextStyle(fontSize: 11, color: Colors.white60)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color),
                  ),
                  child: Text('%$pct', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            if (s.antiReasons.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...s.antiReasons.map((r) => Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('✓ $r', style: const TextStyle(fontSize: 11, color: Colors.greenAccent)),
              )),
            ],
            if (s.counteredReasons.isNotEmpty) ...[
              const SizedBox(height: 6),
              ...s.counteredReasons.map((r) => Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('✗ $r', style: const TextStyle(fontSize: 11, color: Colors.redAccent)),
              )),
            ],
          ],
        ),
      ),
    );
  }
}

// ============ BUILD TAB ============

class BuildTab extends StatefulWidget {
  final DraftState draft;
  const BuildTab({super.key, required this.draft});

  @override
  State<BuildTab> createState() => _BuildTabState();
}

class _BuildTabState extends State<BuildTab> {
  Future<BuildAnalysis>? _future;
  String? _pickId;
  String? _lastSig;

  String _draftSig() =>
      '${widget.draft.enemyPicks.join(",")}|${widget.draft.allyPicks.join(",")}|${widget.draft.allyBans.join(",")}|${widget.draft.enemyBans.join(",")}|${widget.draft.lane}';

  @override
  Widget build(BuildContext context) {
    if (widget.draft.enemyPicks.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Build (Monte Carlo)')),
        body: const Center(child: Text('Add enemy picks first.')),
      );
    }

    final suggestions = suggestHeroes(widget.draft);
    if (suggestions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Build (Monte Carlo)')),
        body: const Center(child: Text('No valid picks found.')),
      );
    }

    final sig = _draftSig();
    if (_future != null && _lastSig != sig) {
      _future = null;
      _lastSig = null;
    }

    final top = suggestions.take(20).toList();
    final validIds = top.map((s) => s.hero.id).toSet();
    final effectivePickId = (_pickId != null && validIds.contains(_pickId))
        ? _pickId!
        : top.first.hero.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Build (10K trials · 1% error)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF151A2E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                children: [
                  const Text('Pick: ', style: TextStyle(fontSize: 13, color: Colors.white70)),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: effectivePickId,
                        isExpanded: true,
                        dropdownColor: const Color(0xFF151A2E),
                        items: top.map((s) => DropdownMenuItem<String>(
                          value: s.hero.id,
                          child: Row(
                            children: [
                              heroAvatar(s.hero, size: 24),
                              const SizedBox(width: 8),
                              Expanded(child: Text('${s.hero.name} (%${s.score.toStringAsFixed(0)})')),
                            ],
                          ),
                        )).toList(),
                        onChanged: (v) => setState(() {
                          _pickId = v;
                          _future = null;
                          _lastSig = null;
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_future == null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.psychology, size: 64, color: Colors.purpleAccent),
                    const SizedBox(height: 16),
                    const Text('10,000 Monte Carlo trials', style: TextStyle(fontSize: 16)),
                    const Text('~1% error · 95% CI', style: TextStyle(fontSize: 12, color: Colors.white60)),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () => setState(() {
                        _future = analyzeBuild(widget.draft, heroOf(effectivePickId), trials: 10000);
                        _lastSig = sig;
                      }),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Run Monte Carlo'),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: FutureBuilder<BuildAnalysis>(
                future: _future,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(child: Text('Error: ${snap.error}'));
                  }
                  if (!snap.hasData) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Simulating 10,000 enemy compositions...'),
                        ],
                      ),
                    );
                  }
                  final a = snap.data!;
                  return ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      Row(
                        children: [
                          heroAvatar(a.pick, size: 40),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text('${a.pick.name} — Counter Build',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Card(
                        color: const Color(0xFF1B2340),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              spellChip(a.recommendedSpell, size: 42),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Recommended Battle Spell',
                                        style: TextStyle(fontSize: 11, color: Colors.white60)),
                                    Text(a.recommendedSpell.name,
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                                    Text('Role: ${a.recommendedSpell.role}',
                                        style: const TextStyle(fontSize: 10, color: Colors.white60)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text('Counter items (ranked by need probability):',
                          style: TextStyle(fontSize: 13, color: Colors.white70)),
                      const SizedBox(height: 8),
                      ...a.items.take(12).map((b) => _itemCard(b)),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _itemCard(BuildResult b) {
    final pct = (b.needProb * 100).toStringAsFixed(1);
    final ciLow = (b.ciLow * 100).toStringAsFixed(1);
    final ciHigh = (b.ciHigh * 100).toStringAsFixed(1);
    final color = b.needProb >= 0.7
        ? Colors.greenAccent
        : b.needProb >= 0.4
            ? Colors.amber
            : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            itemChip(b.item, size: 42),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(b.reason, style: const TextStyle(fontSize: 11, color: Colors.white60)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('%$pct', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
                Text('CI: $ciLow-$ciHigh', style: const TextStyle(fontSize: 9, color: Colors.white60)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
