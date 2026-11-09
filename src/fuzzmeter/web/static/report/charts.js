/*
 * Copyright (c) 2026 Renata Hodovan, Akos Kiss.
 *
 * Licensed under the BSD 3-Clause License
 * <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
 * This file may not be copied, modified, or distributed except
 * according to those terms.
 */

/**
 * Declarative chart, table, matrix, and export rendering utilities.
 */

import {
  aLink,
  byId,
  el,
  fmt,
  fmtInt,
  formatGroupedNumber,
  fmtPct,
  formatShortNumber,
  fromTemplate,
  fuzzerColor,
  part,
  quantile,
} from './report-utils.js';
import { cleanFloats, isFiniteNumber } from './stats.js';

const FONT = '12px system-ui, -apple-system, Segoe UI, Roboto, sans-serif';
// Names of the rows left of a plot; they must stay readable next to the dimmer axis ticks.
const LABEL_FONT = '600 12px system-ui, -apple-system, Segoe UI, Roboto, sans-serif';
const NUMERIC_KINDS = new Set(['int', 'float', 'pct', 'short', 'text-num']);
const EXPORT_FORMATS = [['png', 'Png'], ['pdf', 'Pdf'], ['latex', 'Latex']];
const EXPORT_BACKGROUND = '#ffffff';
const EXPORT_BORDER = 'rgba(148,163,184,.45)';
const EXPORT_HEADER_BG = 'rgba(241,245,249,.95)';
const EXPORT_TEXT = '#17212f';
const EXPORT_MUTED_TEXT = 'rgba(23,33,47,.68)';
export const MIN_DISTRIBUTION_VIOLIN_VALUES = 20;
const CHART_PAD = {
  bar: [14, 16, 106, 56],
  hbar: [14, 56, 32, 16],
  heatmap: [14, 14, 32, 16],
  distribution: [14, 16, 32, 56],
  line: [14, 14, 32, 56],
  scatter: [14, 14, 32, 56],
  stackedArea: [14, 14, 32, 56],
  stackedBar: [14, 16, 76, 56],
};

function cssColor(name, fallback) {
  return getComputedStyle(document.documentElement).getPropertyValue(name).trim() || fallback;
}

function theme() {
  return {
    axis: cssColor('--chart-axis', 'rgba(255,255,255,.18)'),
    bg: cssColor('--canvas-bg', 'rgba(0,0,0,.12)'),
    empty: cssColor('--muted', 'rgba(255,255,255,.64)'),
    grid: cssColor('--chart-grid', 'rgba(255,255,255,.12)'),
    strong: cssColor('--text', 'rgba(255,255,255,.92)'),
    text: cssColor('--chart-text', 'rgba(255,255,255,.72)'),
  };
}

function withAlpha(color, alpha) {
  const value = Number(alpha).toFixed(3);
  if (/^#[0-9a-f]{6}$/i.test(String(color))) {
    const rgb = [1, 3, 5].map((start) => parseInt(color.slice(start, start + 2), 16));
    return `rgba(${rgb.join(',')}, ${value})`;
  }
  if (String(color).startsWith('rgba(')) return String(color).replace(/rgba\(([^)]+),\s*[^,]+\)$/, `rgba($1, ${value})`);
  if (String(color).startsWith('rgb(')) return String(color).replace('rgb(', 'rgba(').replace(')', `, ${value})`);
  return color;
}

function number(value, fallback = 0) {
  return isFiniteNumber(value) ? Number(value) : fallback;
}

function labelFor(entry, index) {
  return String(entry?.label || entry?.id || entry?.fuzzer || entry?.name || `series ${index + 1}`);
}

function colorFor(entry, index) {
  return entry?.color || entry?.color_hint || fuzzerColor(labelFor(entry, index));
}

function prepareCanvas(canvas) {
  const rect = canvas.getBoundingClientRect();
  const width = Math.max(1, Math.floor(rect.width));
  const height = Math.max(1, Math.floor(rect.height));
  const dpr = window.devicePixelRatio || 1;
  canvas.width = width * dpr;
  canvas.height = height * dpr;
  const ctx = canvas.getContext('2d');
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  ctx.font = FONT;
  return { ctx, width, height };
}

function drawNoData(ctx, width, height, message = 'No data') {
  ctx.clearRect(0, 0, width, height);
  ctx.fillStyle = theme().empty;
  ctx.font = FONT;
  ctx.fillText(message, 12, 22);
}

function formatElapsed(seconds) {
  const minutes = Math.round(Math.max(0, number(seconds)) / 60);
  if (minutes < 60) return `${minutes}m`;
  const days = Math.floor(minutes / 1440);
  const hours = Math.floor((minutes % 1440) / 60);
  const rest = minutes % 60;
  if (!days) return rest ? `${hours}h ${rest}m` : `${hours}h`;
  return [`${days}d`, hours || !rest ? `${hours}h` : '', rest ? `${rest}m` : ''].filter(Boolean).join(' ');
}

function formatDateTime(value) {
  const date = new Date(Number(value) * 1000);
  return Number.isNaN(date.getTime()) ? String(value) : date.toLocaleString();
}

function formatExact(value, suffix = '') {
  if (!isFiniteNumber(value)) return '-';
  const n = Number(value);
  const abs = Math.abs(n);
  const maximumFractionDigits = abs >= 1000 ? 0 : (abs >= 100 ? 1 : (abs >= 10 ? 2 : 3));
  return `${formatGroupedNumber(n, { maximumFractionDigits })}${suffix}`;
}

function formatAxis(value, options = {}) {
  if (options.yClampPct || options.mode === 'pct') return `${Math.round(number(value))}%`;
  if (options.decimals && Math.abs(number(value)) < 1000) return number(value).toFixed(options.decimals);
  return formatShortNumber(value);
}

/**
 * Count the decimals that keep neighbouring ticks of an axis distinguishable.
 */
function tickDecimals(step) {
  return step >= 1 || !(step > 0) ? 0 : Math.min(3, Math.ceil(-Math.log10(step)));
}

function formatX(value, options = {}) {
  if (options.xMode === 'time') return Math.abs(number(value)) >= 1e9 ? formatDateTime(value) : formatElapsed(value);
  return options.xDecimals ? number(value).toFixed(options.xDecimals) : String(Math.round(number(value)));
}

function timeTickStep(span) {
  const target = Math.max(60, span / 5);
  return [60, 300, 600, 900, 1800, 3600, 7200, 10800, 21600, 43200, 86400, 172800, 604800]
    .find((step) => step >= target) || 604800;
}

function xTicks(min, max, options = {}) {
  if (options.xScale === 'log') {
    const candidates = [0, 1, 10, 60, 300, 600, 1800, 3600, 10800, 36000, 86400, 604800, 2592000];
    const ticks = Array.from(new Set([min, ...candidates.filter((value) => value > min && value < max), max]));
    return ticks.length <= 7 ? ticks : ticks.filter((_value, index) => index === 0 || index === ticks.length - 1 || index % 2 === 0);
  }
  const span = max - min || 1;
  if (options.xMode !== 'time') return Array.from({ length: 6 }, (_entry, index) => min + span * (index / 5));
  const step = timeTickStep(span);
  const ticks = [];
  for (let value = Math.ceil(min / step) * step; value <= max + step * 0.5; value += step) ticks.push(value);
  return ticks.length ? ticks : [min, max];
}

function normalizeSeries(series = []) {
  return series.map((entry, index) => ({
    id: entry.id || entry.fuzzer || entry.label,
    baselineY: isFiniteNumber(entry.baselineY) ? Number(entry.baselineY) : null,
    color: colorFor(entry, index),
    label: labelFor(entry, index),
    points: (entry.points || [])
      .filter((point) => isFiniteNumber(point.x) && isFiniteNumber(point.y))
      .map((point) => ({
        hi: isFiniteNumber(point.hi) ? Number(point.hi) : null,
        label: point.label || null,
        lo: isFiniteNumber(point.lo) ? Number(point.lo) : null,
        x: Number(point.x),
        xHi: isFiniteNumber(point.x_hi) ? Number(point.x_hi) : null,
        xLo: isFiniteNumber(point.x_lo) ? Number(point.x_lo) : null,
        y: Number(point.y),
      })),
  })).filter((entry) => entry.points.length);
}

function normalizeRows(rows = []) {
  return rows.map((row, index) => ({
    id: row.id || row.fuzzer || row.label,
    color: colorFor(row, index),
    hi: isFiniteNumber(row.hi) ? Number(row.hi) : null,
    label: labelFor(row, index),
    lo: isFiniteNumber(row.lo) ? Number(row.lo) : null,
    value: Number(row.value),
  })).filter((row) => isFiniteNumber(row.value));
}

function normalizeGroups(groups = []) {
  return groups.map((group, groupIndex) => ({
    label: labelFor(group, groupIndex),
    segments: (group.segments || []).map((segment, segmentIndex) => ({
      id: segment.id || segment.fuzzer || segment.label,
      color: colorFor(segment, segmentIndex),
      label: labelFor(segment, segmentIndex),
      value: number(segment.value),
    })),
  })).filter((group) => group.segments.length);
}

function normalizeDistributions(rows = []) {
  return rows.map((row, index) => ({
    id: row.id || row.fuzzer || row.label,
    color: colorFor(row, index),
    label: labelFor(row, index),
    values: cleanFloats(row.values).sort((left, right) => left - right),
  })).filter((row) => row.values.length);
}

export function distributionDensitySegments(values = [], yMin = 0, yMax = 1, bins = 18) {
  const cleanValues = cleanFloats(values);
  const binCount = Math.max(1, Math.floor(number(bins, 18)));
  const min = number(yMin, 0);
  const span = number(yMax, min + 1) - min || 1;
  const histogram = new Array(binCount).fill(0);
  cleanValues.forEach((value) => {
    const ratio = Math.max(0, Math.min(0.999999, (value - min) / span));
    histogram[Math.floor(ratio * binCount)] += 1;
  });
  const peak = Math.max(...histogram, 1);
  const segments = [];
  let segment = [];
  histogram.forEach((count, bin) => {
    if (!count) {
      if (segment.length) segments.push(segment);
      segment = [];
      return;
    }
    const low = min + (bin / binCount) * span;
    const high = min + ((bin + 1) / binCount) * span;
    segment.push({
      density: count / peak,
      high,
      low,
      value: (low + high) / 2,
    });
  });
  if (segment.length) segments.push(segment);
  return segments;
}

export function shouldDrawDistributionViolin(values = []) {
  return cleanFloats(values).length >= MIN_DISTRIBUTION_VIOLIN_VALUES;
}

function normalizeSpec(spec = {}) {
  const kind = spec.kind || 'line';
  const options = spec.options || {};
  if (kind === 'bar' || kind === 'hbar') return { ...spec, kind, options, rows: normalizeRows(spec.rows) };
  if (kind === 'stackedBar') return { ...spec, kind, options, groups: normalizeGroups(spec.groups) };
  if (kind === 'distribution') return { ...spec, kind, options, rows: normalizeDistributions(spec.rows) };
  return { ...spec, kind, options, series: normalizeSeries(spec.series) };
}

function seriesBounds(spec) {
  const values = spec.series.flatMap((entry) => [
    ...entry.points.flatMap((point) => cleanFloats([point.y, point.lo, point.hi])),
    ...cleanFloats([entry.baselineY]),
  ]);
  const xs = spec.series.flatMap((entry) => entry.points.flatMap((point) => cleanFloats([point.x, point.xLo, point.xHi])));
  return {
    xMax: Math.max(...xs),
    xMin: Math.min(...xs),
    yMax: Math.max(...values),
    yMin: Math.min(...values),
  };
}

/**
 * Pick the integer step between ticks of an axis that counts whole things, aiming at about five ticks.
 */
export function integerTickStep(max) {
  const raw = Math.max(1, Math.ceil(max / 5));
  const magnitude = 10 ** Math.floor(Math.log10(raw));
  return [1, 2, 5, 10].map((factor) => factor * magnitude).find((step) => step >= raw);
}

/**
 * Pick readable tick values for a logarithmic axis: 1, 2, 5 times a power of ten within the range.
 */
export function logTicks(min, max) {
  const ticks = [];
  for (let power = 0; 10 ** power <= max * 10; power += 1) {
    [1, 2, 5].forEach((factor) => {
      const value = factor * 10 ** power;
      if (value >= min && value <= max) ticks.push(value);
    });
  }
  return ticks.length >= 2 ? ticks : [min, max];
}

function chartBounds(spec) {
  if (spec.kind === 'hbar') {
    const max = Math.max(...spec.rows.map((row) => Math.max(row.value, row.hi ?? 0)), 1);
    const step = spec.options.integer ? integerTickStep(max) : null;
    return { xMax: step ? step * Math.ceil(max / step) : max * 1.08, xMin: 0, xStep: step, yMax: spec.rows.length, yMin: 0 };
  }
  if (spec.kind === 'bar') {
    const max = Math.max(...spec.rows.map((row) => row.value), 1);
    if (spec.options.integer) {
      const step = integerTickStep(max);
      return { xMax: spec.rows.length, xMin: 0, yMax: step * Math.ceil(max / step), yMin: 0, yStep: step };
    }
    return { xMax: spec.rows.length, xMin: 0, yMax: number(spec.options.yMax, max * 1.08), yMin: 0 };
  }
  if (spec.kind === 'stackedBar') {
    const max = Math.max(...spec.groups.map((group) => group.segments.reduce((sum, segment) => sum + segment.value, 0)), 1);
    return { xMax: spec.groups.length, xMin: 0, yMax: number(spec.options.yMax, max * 1.08), yMin: 0 };
  }
  if (spec.kind === 'distribution') {
    const values = spec.rows.flatMap((row) => row.values);
    const min = Math.min(...values);
    const max = Math.max(...values);
    const pad = max > min ? (max - min) * 0.1 : (spec.options.mode === 'pct' ? 0.5 : 1);
    return {
      xMax: spec.rows.length,
      xMin: 0,
      yMax: spec.options.mode === 'pct' ? Math.min(100, max + pad) : max + pad,
      yMin: spec.options.mode === 'pct' ? Math.max(0, min - pad) : min - pad,
    };
  }
  if (spec.kind === 'stackedArea') {
    const xs = Array.from(new Set(spec.series.flatMap((entry) => entry.points.map((point) => point.x)))).sort((a, b) => a - b);
    const totals = xs.map((x) => spec.series.reduce((sum, entry) => sum + number(entry.points.find((point) => point.x === x)?.y), 0));
    return { xMax: xs.at(-1), xMin: xs[0], xValues: xs, yMax: number(spec.options.yMax, Math.max(0, ...totals) * 1.08), yMin: 0 };
  }
  const bounds = seriesBounds(spec);
  if (spec.kind === 'scatter' && spec.options.yLabels?.length) {
    return { ...bounds, xMin: 0, xMax: Math.max(1, bounds.xMax * 1.05), yMin: -0.5, yMax: spec.options.yLabels.length - 0.5 };
  }
  if (spec.kind === 'scatter') {
    if (spec.options.xMode === 'time') {
      return { ...bounds, xMin: 0, xMax: Math.max(1, bounds.xMax * 1.05), yMin: 0, yMax: Math.max(1, bounds.yMax * 1.08) };
    }
    // Elsewhere the axes follow the data, so points that sit close together are not squeezed into a corner.
    const padded = (min, max) => {
      const pad = (max - min) * 0.08 || Math.abs(max) * 0.08 || 1;
      return [Math.max(0, min - pad), max + pad];
    };
    const [xMin, xMax] = padded(bounds.xMin, bounds.xMax);
    const [yMin, yMax] = padded(bounds.yMin, bounds.yMax);
    return { ...bounds, xMax, xMin, yMax, yMin };
  }
  const pad = (bounds.yMax - bounds.yMin) * 0.08;
  let yMin = Math.max(0, bounds.yMin - pad);
  let yMax = bounds.yMax + pad;
  if (spec.options.yClampPct) {
    yMin = Math.max(0, yMin);
    yMax = Math.min(100, yMax);
  }
  if (!isFiniteNumber(yMin) || !isFiniteNumber(yMax) || yMin === yMax) {
    yMin = spec.options.yClampPct ? Math.max(0, number(bounds.yMin, 50) - 1) : 0;
    yMax = spec.options.yClampPct ? Math.min(100, number(bounds.yMax, 50) + 1) : 1;
  }
  return { ...bounds, yMax, yMin };
}

function hasRenderableData(spec) {
  if (spec.kind === 'bar' || spec.kind === 'hbar') return spec.rows.length > 0;
  if (spec.kind === 'stackedBar') return spec.groups.some((group) => group.segments.some((segment) => segment.value > 0));
  if (spec.kind === 'distribution') return spec.rows.length > 0;
  return spec.series.length > 0;
}

/**
 * Tell whether the fuzzer names under a distribution fit their slots, and the room they
 * need below the plot when they have to be turned.
 */
function distributionLabels(spec, width) {
  const [, right, bottom, left] = CHART_PAD.distribution;
  if (spec.kind !== 'distribution' || !spec.rows.length) return { rotate: false, bottom };
  const ctx = document.createElement('canvas').getContext('2d');
  ctx.font = FONT;
  const widest = Math.max(...spec.rows.map((row) => ctx.measureText(row.label).width));
  const slot = (width - left - right) / spec.rows.length;
  if (widest <= slot * 0.9) return { rotate: false, bottom };
  return { rotate: true, bottom: Math.ceil(widest * Math.SQRT1_2) + 22 };
}

function makeFrame(canvas, spec) {
  const prepared = prepareCanvas(canvas);
  const [padTop, right, padBottom, padLeft] = CHART_PAD[spec.kind] || CHART_PAD.line;
  const top = padTop + (spec.options.yTitle ? 16 : 0);
  // Horizontal bars name each row to the left of the plot, so the labels set the left padding.
  const rowLabels = spec.kind === 'hbar' ? spec.rows.map((row) => row.label) : (spec.options.yLabels || []);
  const left = rowLabels.length
    ? Math.ceil(Math.max(0, ...rowLabels.map((label) => prepared.ctx.measureText(label).width))) + padLeft
    : padLeft;
  const { rotate: rotateLabels, bottom: distributionBottom } = spec.kind === 'distribution'
    ? distributionLabels(spec, prepared.width)
    : { rotate: false, bottom: padBottom };
  let bottom = distributionBottom + (spec.options.xTitle ? 18 : 0);
  if (spec.kind === 'bar' || spec.kind === 'stackedBar') {
    const labels = spec.kind === 'bar' ? spec.rows.map((row) => row.label) : spec.groups.map((group) => group.label);
    const compact = spec.options.compactLabels && canvas.id !== 'chartModalCanvas';
    const widest = Math.max(0, ...labels.map((label) => prepared.ctx.measureText(
      compact && label.length > 10 ? `${label.slice(0, 9)}…` : label,
    ).width));
    bottom = Math.max(padBottom, Math.ceil(widest * Math.SQRT1_2) + 52);
  }
  const bounds = chartBounds(spec);
  const plotWidth = prepared.width - left - right;
  const plotHeight = prepared.height - top - bottom;
  const xTransform = spec.options.xScale === 'log' ? Math.log1p : (value) => value;
  const yTransform = spec.options.yScale === 'log' ? Math.log1p : (value) => value;
  const xMin = xTransform(bounds.xMin);
  const yMin = yTransform(bounds.yMin);
  const xSpan = xTransform(bounds.xMax) - xMin || 1;
  const ySpan = yTransform(bounds.yMax) - yMin || 1;
  return {
    ...prepared,
    ...bounds,
    bottom,
    canvas,
    left,
    plotHeight,
    plotWidth,
    right,
    rotateLabels,
    spec,
    top,
    x(value) { return left + ((xTransform(value) - xMin) / xSpan) * plotWidth; },
    y(value) { return top + (1 - ((yTransform(value) - yMin) / ySpan)) * plotHeight; },
  };
}

function drawHorizontalAxes(frame, style) {
  const { ctx, left, plotHeight, plotWidth, spec, top } = frame;
  const count = frame.xStep ? Math.round(frame.xMax / frame.xStep) : 5;
  for (let step = 0; step <= count; step += 1) {
    const value = frame.xMax * (step / count);
    const x = frame.x(value);
    ctx.strokeStyle = style.grid;
    ctx.beginPath();
    ctx.moveTo(x, top);
    ctx.lineTo(x, top + plotHeight);
    ctx.stroke();
    ctx.fillStyle = style.text;
    ctx.textAlign = 'center';
    ctx.fillText(formatAxis(value, { ...spec.options, decimals: tickDecimals(frame.xMax / count) }), x, top + plotHeight + 18);
    ctx.textAlign = 'start';
  }
  ctx.strokeStyle = style.axis;
  ctx.beginPath();
  ctx.moveTo(left, top);
  ctx.lineTo(left, top + plotHeight);
  ctx.lineTo(left + plotWidth, top + plotHeight);
  ctx.stroke();
  if (spec.options.xTitle) {
    ctx.fillStyle = style.text;
    ctx.textAlign = 'right';
    ctx.fillText(spec.options.xTitle, left + plotWidth, top + plotHeight + 36);
    ctx.textAlign = 'start';
  }
}

function drawFrame(frame) {
  const style = theme();
  const { ctx, height, left, plotHeight, plotWidth, spec, top } = frame;
  ctx.clearRect(0, 0, frame.width, height);
  ctx.font = FONT;
  ctx.lineWidth = 1;
  if (spec.kind === 'hbar') return drawHorizontalAxes(frame, style);
  const yLabels = spec.options.yLabels || [];
  const tickCount = frame.yStep ? Math.round((frame.yMax - frame.yMin) / frame.yStep) : 5;
  const yTicks = yLabels.length
    ? yLabels.map((_label, index) => index)
    : (spec.options.yScale === 'log'
      ? logTicks(frame.yMin, frame.yMax)
      : Array.from({ length: tickCount + 1 }, (_entry, step) => frame.yMin + (frame.yMax - frame.yMin) * (step / tickCount)));
  for (const value of yTicks) {
    const y = frame.y(value);
    ctx.strokeStyle = style.grid;
    ctx.beginPath();
    ctx.moveTo(left, y);
    ctx.lineTo(left + plotWidth, y);
    ctx.stroke();
    ctx.fillStyle = yLabels.length ? style.strong : style.text;
    if (yLabels.length) {
      ctx.font = LABEL_FONT;
      ctx.textAlign = 'right';
      ctx.fillText(yLabels[value], left - 8, y + 4);
      ctx.textAlign = 'start';
      ctx.font = FONT;
    } else {
      ctx.fillText(formatAxis(value, { ...spec.options, decimals: tickDecimals((frame.yMax - frame.yMin) / tickCount) }), 8, y + 4);
    }
  }
  ctx.strokeStyle = style.axis;
  ctx.beginPath();
  ctx.moveTo(left, top);
  ctx.lineTo(left, top + plotHeight);
  ctx.lineTo(left + plotWidth, top + plotHeight);
  ctx.stroke();
  if (spec.kind === 'bar' || spec.kind === 'stackedBar' || spec.kind === 'distribution') return;
  const xOptions = spec.kind === 'scatter' && spec.options.xMode !== 'time'
    ? { ...spec.options, xDecimals: tickDecimals((frame.xMax - frame.xMin) / 5) }
    : spec.options;
  xTicks(frame.xMin, frame.xMax, spec.options).forEach((value) => {
    const x = frame.x(value);
    ctx.strokeStyle = style.grid;
    ctx.beginPath();
    ctx.moveTo(x, top);
    ctx.lineTo(x, top + plotHeight);
    ctx.stroke();
    ctx.fillStyle = style.text;
    ctx.fillText(formatX(value, xOptions), x - 10, top + plotHeight + 18);
  });
  ctx.fillStyle = style.text;
  if (spec.options.xTitle) {
    ctx.textAlign = 'right';
    ctx.fillText(spec.options.xTitle, left + plotWidth, top + plotHeight + 36);
    ctx.textAlign = 'start';
  }
  if (spec.options.yTitle) ctx.fillText(spec.options.yTitle, 8, top - 6);
}

function drawRotatedLabel(ctx, text, x, y) {
  ctx.save();
  ctx.textAlign = 'right';
  ctx.textBaseline = 'middle';
  ctx.translate(x, y);
  ctx.rotate(-Math.PI / 4);
  ctx.fillText(String(text), 0, 0);
  ctx.restore();
}

function wrapLabelLines(ctx, text, maxWidth) {
  const tokens = String(text).split(/([\s/_-]+)/).filter(Boolean);
  if (!tokens.length) return [String(text)];
  const lines = [];
  let current = '';
  tokens.forEach((token) => {
    const candidate = current ? `${current}${token}` : token.trimStart();
    if (current && ctx.measureText(candidate).width > maxWidth) {
      lines.push(current.trim());
      current = token.trimStart();
    } else {
      current = candidate;
    }
  });
  if (current.trim()) lines.push(current.trim());
  return lines.length ? lines : [String(text)];
}

function drawWrappedLabel(ctx, text, centerX, topY, maxWidth, maxLines = 3, lineHeight = 14) {
  const lines = wrapLabelLines(ctx, text, maxWidth).slice(0, maxLines);
  ctx.save();
  ctx.textAlign = 'center';
  ctx.textBaseline = 'top';
  lines.forEach((line, index) => {
    ctx.fillText(line, centerX, topY + index * lineHeight, maxWidth);
  });
  ctx.restore();
}

function drawLine(frame) {
  const { ctx, spec } = frame;
  spec.series.forEach((entry) => {
    const band = entry.points.filter((point) => isFiniteNumber(point.lo) && isFiniteNumber(point.hi));
    if (band.length > 1) {
      ctx.fillStyle = withAlpha(entry.color, 0.16);
      ctx.beginPath();
      band.forEach((point, index) => {
        const x = frame.x(point.x);
        const y = frame.y(point.hi);
        if (!index) ctx.moveTo(x, y);
        else ctx.lineTo(x, y);
      });
      for (let index = band.length - 1; index >= 0; index -= 1) ctx.lineTo(frame.x(band[index].x), frame.y(band[index].lo));
      ctx.closePath();
      ctx.fill();
    }
    ctx.strokeStyle = entry.color;
    ctx.lineWidth = 2;
    ctx.beginPath();
    entry.points.forEach((point, index) => {
      const x = frame.x(point.x);
      const y = frame.y(point.y);
      if (!index) ctx.moveTo(x, y);
      else ctx.lineTo(x, y);
    });
    ctx.stroke();
    if (isFiniteNumber(entry.baselineY)) {
      ctx.save();
      ctx.setLineDash([6, 4]);
      ctx.strokeStyle = withAlpha(entry.color, 0.85);
      ctx.lineWidth = 1.5;
      ctx.beginPath();
      ctx.moveTo(frame.left, frame.y(entry.baselineY));
      ctx.lineTo(frame.left + frame.plotWidth, frame.y(entry.baselineY));
      ctx.stroke();
      ctx.restore();
    }
  });
}

function drawScatter(frame) {
  frame.spec.series.forEach((entry) => {
    frame.ctx.fillStyle = entry.color;
    frame.ctx.strokeStyle = theme().text;
    // Points carry no text of their own: names that overlap are unreadable, so the legend and hover name them.
    entry.points.forEach((point) => {
      // Interquartile ranges over the repetitions, when the point summarizes several.
      frame.ctx.save();
      frame.ctx.strokeStyle = withAlpha(entry.color, 0.7);
      frame.ctx.lineWidth = 1.5;
      frame.ctx.beginPath();
      if (isFiniteNumber(point.xLo) && isFiniteNumber(point.xHi)) {
        frame.ctx.moveTo(frame.x(point.xLo), frame.y(point.y));
        frame.ctx.lineTo(frame.x(point.xHi), frame.y(point.y));
      }
      if (isFiniteNumber(point.lo) && isFiniteNumber(point.hi)) {
        frame.ctx.moveTo(frame.x(point.x), frame.y(point.lo));
        frame.ctx.lineTo(frame.x(point.x), frame.y(point.hi));
      }
      frame.ctx.stroke();
      frame.ctx.restore();
      frame.ctx.beginPath();
      frame.ctx.arc(frame.x(point.x), frame.y(point.y), 5, 0, Math.PI * 2);
      frame.ctx.fill();
      frame.ctx.stroke();
    });
  });
}

function drawHorizontalBars(frame) {
  const { ctx, spec } = frame;
  const slot = frame.plotHeight / Math.max(1, spec.rows.length);
  const barHeight = Math.max(6, Math.min(20, slot * 0.7));
  spec.rows.forEach((row, index) => {
    const centerY = frame.top + slot * (index + 0.5);
    ctx.fillStyle = row.color;
    ctx.fillRect(frame.left, centerY - barHeight / 2, Math.max(0, frame.x(row.value) - frame.left), barHeight);
    ctx.fillStyle = theme().strong;
    ctx.font = LABEL_FONT;
    ctx.textAlign = 'right';
    ctx.fillText(row.label, frame.left - 8, centerY + 4);
    ctx.textAlign = 'start';
    ctx.fillStyle = theme().text;
    ctx.font = FONT;
    // Interquartile range across repetitions, as a whisker over the bar.
    let valueEnd = frame.x(row.value);
    if (isFiniteNumber(row.lo) && isFiniteNumber(row.hi)) {
      ctx.strokeStyle = theme().text;
      ctx.lineWidth = 1.5;
      ctx.beginPath();
      ctx.moveTo(frame.x(row.lo), centerY);
      ctx.lineTo(frame.x(row.hi), centerY);
      ctx.moveTo(frame.x(row.lo), centerY - 4);
      ctx.lineTo(frame.x(row.lo), centerY + 4);
      ctx.moveTo(frame.x(row.hi), centerY - 4);
      ctx.lineTo(frame.x(row.hi), centerY + 4);
      ctx.stroke();
      valueEnd = Math.max(valueEnd, frame.x(row.hi));
    }
    ctx.fillText(formatExact(row.value), valueEnd + 6, centerY + 4);
  });
}

function drawStackedArea(frame) {
  const { ctx, spec, xValues } = frame;
  const cumulative = new Array(xValues.length).fill(0);
  spec.series.forEach((entry) => {
    const pointMap = new Map(entry.points.map((point) => [point.x, point.y]));
    const upper = xValues.map((x, index) => cumulative[index] + number(pointMap.get(x)));
    ctx.fillStyle = withAlpha(entry.color, 0.72);
    ctx.beginPath();
    xValues.forEach((x, index) => {
      const px = frame.x(x);
      const py = frame.y(upper[index]);
      if (!index) ctx.moveTo(px, py);
      else ctx.lineTo(px, py);
    });
    for (let index = xValues.length - 1; index >= 0; index -= 1) ctx.lineTo(frame.x(xValues[index]), frame.y(cumulative[index]));
    ctx.closePath();
    ctx.fill();
    ctx.strokeStyle = withAlpha(entry.color, 0.95);
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    xValues.forEach((x, index) => {
      const px = frame.x(x);
      const py = frame.y(upper[index]);
      if (!index) ctx.moveTo(px, py);
      else ctx.lineTo(px, py);
    });
    ctx.stroke();
    upper.forEach((value, index) => {
      cumulative[index] = value;
    });
  });
}

function drawBars(frame) {
  const rows = frame.spec.rows;
  const slot = frame.plotWidth / Math.max(1, rows.length);
  const barWidth = Math.max(8, Math.min(48, slot * 0.64));
  frame.ctx.fillStyle = theme().text;
  rows.forEach((row, index) => {
    const x = frame.left + slot * (index + 0.5) - barWidth / 2;
    const y = frame.y(row.value);
    frame.ctx.fillStyle = row.color;
    frame.ctx.fillRect(x, y, barWidth, frame.top + frame.plotHeight - y);
    frame.ctx.fillStyle = theme().text;
    const label = frame.spec.options.compactLabels && frame.canvas.id !== 'chartModalCanvas' && row.label.length > 10
      ? `${row.label.slice(0, 9)}…` : row.label;
    drawRotatedLabel(frame.ctx, label, x + barWidth / 2 + 4, frame.height - frame.bottom + 44);
  });
}

function drawStackedBars(frame) {
  const groups = frame.spec.groups;
  const slot = frame.plotWidth / Math.max(1, groups.length);
  const barWidth = Math.max(10, Math.min(56, slot * 0.7));
  groups.forEach((group, groupIndex) => {
    const x = frame.left + slot * (groupIndex + 0.5) - barWidth / 2;
    let accumulated = 0;
    group.segments.forEach((segment) => {
      const yTop = frame.y(accumulated + segment.value);
      const yBottom = frame.y(accumulated);
      frame.ctx.fillStyle = segment.color;
      frame.ctx.fillRect(x, yTop, barWidth, Math.max(1, yBottom - yTop));
      accumulated += segment.value;
    });
    frame.ctx.fillStyle = theme().text;
    drawRotatedLabel(frame.ctx, group.label, x + barWidth / 2 + 4, frame.height - frame.bottom + 44);
  });
}

function drawDistribution(frame) {
  const rows = frame.spec.rows;
  const slot = frame.plotWidth / Math.max(1, rows.length);
  const hitboxes = [];
  frame.ctx.fillStyle = theme().text;
  rows.forEach((row, index) => {
    const centerX = frame.left + slot * (index + 0.5);
    const min = row.values[0];
    const max = row.values.at(-1);
    const q1 = quantile(row.values, 0.25);
    const median = quantile(row.values, 0.5);
    const q3 = quantile(row.values, 0.75);
    const bins = Math.max(18, Math.min(42, row.values.length * 2));
    const maxHalfWidth = Math.max(16, Math.min(slot * 0.33, 40));
    if (shouldDrawDistributionViolin(row.values)) {
      frame.ctx.fillStyle = withAlpha(row.color, 0.24);
      frame.ctx.strokeStyle = withAlpha(row.color, 0.62);
      frame.ctx.lineWidth = 1.2;
      distributionDensitySegments(row.values, frame.yMin, frame.yMax, bins).forEach((segment) => {
        const left = [];
        const right = [];
        segment.forEach((bin) => {
          const half = bin.density * maxHalfWidth;
          left.push([centerX - half, frame.y(bin.low)], [centerX - half, frame.y(bin.high)]);
          right.push([centerX + half, frame.y(bin.low)], [centerX + half, frame.y(bin.high)]);
        });
        frame.ctx.beginPath();
        left.forEach(([x, y], pointIndex) => {
          if (!pointIndex) frame.ctx.moveTo(x, y);
          else frame.ctx.lineTo(x, y);
        });
        right.reverse().forEach(([x, y]) => frame.ctx.lineTo(x, y));
        frame.ctx.closePath();
        frame.ctx.fill();
        frame.ctx.stroke();
      });
    }
    frame.ctx.fillStyle = withAlpha(row.color, 0.72);
    const lanes = Math.max(3, Math.ceil(Math.sqrt(row.values.length)));
    row.values.forEach((value, valueIndex) => {
      const lane = valueIndex % lanes;
      const offset = lanes <= 1 ? 0 : ((lane / (lanes - 1)) - 0.5) * maxHalfWidth * 1.1;
      frame.ctx.beginPath();
      frame.ctx.arc(centerX + offset, frame.y(value), 4, 0, Math.PI * 2);
      frame.ctx.fill();
    });
    frame.ctx.strokeStyle = row.color;
    frame.ctx.beginPath();
    frame.ctx.moveTo(centerX, frame.y(min));
    frame.ctx.lineTo(centerX, frame.y(max));
    frame.ctx.moveTo(centerX - 8, frame.y(min));
    frame.ctx.lineTo(centerX + 8, frame.y(min));
    frame.ctx.moveTo(centerX - 8, frame.y(max));
    frame.ctx.lineTo(centerX + 8, frame.y(max));
    frame.ctx.stroke();
    frame.ctx.fillStyle = withAlpha(row.color, 0.28);
    frame.ctx.beginPath();
    frame.ctx.rect(centerX - 9, frame.y(q3), 18, Math.max(1, frame.y(q1) - frame.y(q3)));
    frame.ctx.fill();
    frame.ctx.stroke();
    frame.ctx.beginPath();
    frame.ctx.moveTo(centerX - 9, frame.y(median));
    frame.ctx.lineTo(centerX + 9, frame.y(median));
    frame.ctx.stroke();
    frame.ctx.fillStyle = theme().text;
    if (frame.rotateLabels) drawRotatedLabel(frame.ctx, row.label, centerX + 4, frame.height - frame.bottom + 12);
    else drawWrappedLabel(frame.ctx, row.label, centerX, frame.height - frame.bottom + 20, slot * 0.9, 1);
    hitboxes.push({ count: row.values.length, label: row.label, max, median, min, q1, q3, x0: centerX - slot * 0.45, x1: centerX + slot * 0.45, y0: frame.top, y1: frame.height - frame.bottom });
  });
  frame.canvas._distributionPayload = { hitboxes, mode: frame.spec.options.mode };
  frame.canvas.style.cursor = hitboxes.length ? 'crosshair' : 'default';
}

/**
 * Draw a heatmap with one row per series, one column per x value and, when given, a bar of the
 * count behind each column above it. Returns the geometry the hover needs.
 */
function drawHeatmap(prepared, spec) {
  const { ctx, height, width } = prepared;
  const style = theme();
  const rows = spec.series;
  const columns = Array.from(new Set(rows.flatMap((entry) => entry.points.map((point) => point.x)))).sort((a, b) => a - b);
  const totals = new Map((spec.totals || []).map((entry) => [Number(entry.x), Number(entry.total)]));
  const left = Math.ceil(Math.max(0, ...rows.map((entry) => ctx.measureText(entry.label).width))) + CHART_PAD.heatmap[3] + 8;
  const top = CHART_PAD.heatmap[0] + (totals.size ? 56 : 0);
  const plotWidth = width - left - CHART_PAD.heatmap[1];
  const plotHeight = height - top - CHART_PAD.heatmap[2] - (spec.options.xTitle ? 18 : 0);
  const layout = { cellHeight: plotHeight / rows.length, cellWidth: plotWidth / columns.length, left, plotHeight, plotWidth, top };
  const values = rows.map((entry) => new Map(entry.points.map((point) => [point.x, point])));
  const peak = Math.max(1e-9, ...rows.flatMap((entry) => entry.points.map((point) => point.y)));
  const base = '#2f6fb3';
  ctx.clearRect(0, 0, width, height);
  ctx.font = FONT;
  rows.forEach((entry, row) => {
    const y = top + row * layout.cellHeight;
    ctx.fillStyle = style.strong;
    ctx.font = LABEL_FONT;
    ctx.textAlign = 'right';
    ctx.fillText(entry.label, left - 8, y + layout.cellHeight / 2 + 4);
    ctx.textAlign = 'start';
    ctx.font = FONT;
    columns.forEach((column, index) => {
      const x = left + index * layout.cellWidth;
      const point = values[row].get(column);
      if (!point) {
        // No data in this window: an empty outline, not a zero.
        ctx.strokeStyle = style.grid;
        ctx.strokeRect(x + 0.5, y + 0.5, layout.cellWidth - 1, layout.cellHeight - 1);
        return;
      }
      const intensity = Math.min(1, point.y / peak);
      ctx.fillStyle = withAlpha(base, 0.08 + 0.92 * intensity);
      ctx.fillRect(x + 0.5, y + 0.5, layout.cellWidth - 1, layout.cellHeight - 1);
      if (layout.cellWidth >= 30 && layout.cellHeight >= 14) {
        ctx.fillStyle = intensity > 0.55 ? '#ffffff' : style.text;
        ctx.textAlign = 'center';
        ctx.fillText(point.y >= 9.5 || point.y === 0 ? String(Math.round(point.y)) : point.y.toFixed(1), x + layout.cellWidth / 2, y + layout.cellHeight / 2 + 4);
        ctx.textAlign = 'start';
      }
    });
  });
  const stride = Math.max(1, Math.ceil(56 / layout.cellWidth));
  ctx.fillStyle = style.text;
  columns.forEach((column, index) => {
    if (index % stride) return;
    ctx.textAlign = 'center';
    ctx.fillText(formatElapsed(column), left + (index + 0.5) * layout.cellWidth, top + plotHeight + 16);
    ctx.textAlign = 'start';
  });
  if (spec.options.xTitle) {
    ctx.textAlign = 'right';
    ctx.fillText(spec.options.xTitle, left + plotWidth, top + plotHeight + 34);
    ctx.textAlign = 'start';
  }
  if (totals.size) {
    const peakTotal = Math.max(1, ...totals.values());
    ctx.fillText(`${spec.options.yTitle || 'Total'} (max ${formatShortNumber(peakTotal)})`, left, CHART_PAD.heatmap[0] - 2);
    ctx.fillStyle = withAlpha(style.text, 0.45);
    columns.forEach((column, index) => {
      const barHeight = 34 * (totals.get(column) || 0) / peakTotal;
      ctx.fillRect(left + index * layout.cellWidth + 1, top - 6 - barHeight, Math.max(1, layout.cellWidth - 2), barHeight);
    });
  }
  return { columns, kind: 'heatmap', layout, series: rows, totals: Object.fromEntries(totals) };
}

const MARK_RENDERERS = {
  bar: drawBars,
  hbar: drawHorizontalBars,
  distribution: drawDistribution,
  line: drawLine,
  scatter: drawScatter,
  stackedArea: drawStackedArea,
  stackedBar: drawStackedBars,
};

function tooltip(canvas) {
  if (canvas._chartTooltip) return canvas._chartTooltip;
  const tip = el('div', 'chart-tooltip');
  tip.hidden = true;
  canvas.parentElement.appendChild(tip);
  canvas._chartTooltip = tip;
  return tip;
}

// Puts the tooltip beside the pointer, on its left side when the chart's right edge would cut it off.
function placeTooltip(tip, rect, x, y) {
  tip.hidden = false;
  const width = tip.offsetWidth || 0;
  const height = tip.offsetHeight || 0;
  tip.style.left = `${x + 12 + width > rect.width ? Math.max(10, x - 12 - width) : x + 12}px`;
  tip.style.top = `${Math.max(10, Math.min(y + 12, rect.height - height - 10))}px`;
}

function hideTooltip(canvas) {
  if (canvas._chartTooltip) canvas._chartTooltip.hidden = true;
}

function installLineTooltip(canvas) {
  if (canvas._lineTooltipInstalled || !canvas.parentElement) return;
  canvas.addEventListener('mouseleave', () => hideTooltip(canvas));
  canvas.addEventListener('mousemove', (event) => {
    const payload = canvas._chartPayload;
    if (!payload || payload.kind !== 'line') return hideTooltip(canvas);
    const rect = canvas.getBoundingClientRect();
    const x = event.clientX - rect.left;
    const y = event.clientY - rect.top;
    if (x < payload.left || x > payload.left + payload.plotWidth || y < payload.top || y > payload.top + payload.plotHeight) return hideTooltip(canvas);
    const ratio = (x - payload.left) / payload.plotWidth;
    const targetX = payload.options.xScale === 'log'
      ? Math.expm1(Math.log1p(payload.xMin) + ratio * (Math.log1p(payload.xMax) - Math.log1p(payload.xMin)))
      : payload.xMin + ratio * ((payload.xMax - payload.xMin) || 1);
    let anchor = null;
    payload.series.flatMap((entry) => entry.points).forEach((point) => {
      if (!anchor || Math.abs(point.x - targetX) < Math.abs(anchor.x - targetX)) anchor = point;
    });
    if (!anchor) return hideTooltip(canvas);
    const rows = payload.series.map((entry) => {
      const latest = entry.points.reduce((best, point) => (
        point.x <= anchor.x && (!best || point.x > best.x) ? point : best
      ), null);
      return latest ? { color: entry.color, label: entry.label, value: latest.y } : null;
    }).filter(Boolean).sort((left, right) => right.value - left.value);
    const tip = tooltip(canvas);
    tip.textContent = '';
    tip.appendChild(el('div', 'chart-tooltip-title', payload.options.xMode === 'time' ? formatX(anchor.x, payload.options) : String(Math.round(anchor.x))));
    const list = el('div', 'chart-tooltip-list');
    rows.forEach((row) => {
      const item = el('div', 'chart-tooltip-row');
      const label = el('div', 'chart-tooltip-label');
      const swatch = el('span', 'legend-swatch');
      swatch.style.background = row.color;
      label.appendChild(swatch);
      label.appendChild(el('span', null, row.label));
      item.appendChild(label);
      item.appendChild(el('div', 'chart-tooltip-value', formatExact(row.value, payload.options.yClampPct ? '%' : '')));
      list.appendChild(item);
    });
    tip.appendChild(list);
    placeTooltip(tip, rect, x, y);
  });
  canvas._lineTooltipInstalled = true;
}

function installValueTooltip(canvas) {
  if (canvas._valueTooltipInstalled || !canvas.parentElement) return;
  canvas.addEventListener('mouseleave', () => hideTooltip(canvas));
  canvas.addEventListener('mousemove', (event) => {
    const payload = canvas._chartPayload;
    if (!payload || !['bar', 'hbar', 'stackedBar', 'stackedArea', 'scatter'].includes(payload.kind)) return hideTooltip(canvas);
    const rect = canvas.getBoundingClientRect();
    const x = event.clientX - rect.left;
    const y = event.clientY - rect.top;
    if (x < payload.left || x > payload.left + payload.plotWidth || y < payload.top || y > payload.top + payload.plotHeight) return hideTooltip(canvas);
    const xFraction = (x - payload.left) / payload.plotWidth;
    const yFraction = 1 - (y - payload.top) / payload.plotHeight;
    const yValue = payload.options.yScale === 'log'
      ? Math.expm1(Math.log1p(payload.yMin) + yFraction * (Math.log1p(payload.yMax) - Math.log1p(payload.yMin)))
      : payload.yMin + yFraction * (payload.yMax - payload.yMin);
    const xPixel = (value) => payload.left + (
      payload.options.xScale === 'log'
        ? (Math.log1p(value) - Math.log1p(payload.xMin)) / (Math.log1p(payload.xMax) - Math.log1p(payload.xMin) || 1)
        : (value - payload.xMin) / (payload.xMax - payload.xMin || 1)
    ) * payload.plotWidth;
    const yPixel = (value) => payload.top + (1 - (
      payload.options.yScale === 'log'
        ? (Math.log1p(value) - Math.log1p(payload.yMin)) / (Math.log1p(payload.yMax) - Math.log1p(payload.yMin) || 1)
        : (value - payload.yMin) / (payload.yMax - payload.yMin || 1)
    )) * payload.plotHeight;
    let title;
    let rows;
    if (payload.kind === 'bar') {
      const row = payload.rows[Math.min(payload.rows.length - 1, Math.floor(xFraction * payload.rows.length))];
      title = row.label;
      rows = [{ color: row.color, label: 'Value', value: row.value }];
    } else if (payload.kind === 'hbar') {
      const row = payload.rows[Math.min(payload.rows.length - 1, Math.floor((1 - yFraction) * payload.rows.length))];
      title = row.label;
      rows = [{ color: row.color, label: 'Value', value: row.value }];
      if (isFiniteNumber(row.lo) && isFiniteNumber(row.hi)) rows.push({ color: row.color, label: 'IQR', text: `${formatExact(row.lo)} to ${formatExact(row.hi)}` });
    } else if (payload.kind === 'stackedBar') {
      const group = payload.groups[Math.min(payload.groups.length - 1, Math.floor(xFraction * payload.groups.length))];
      let total = 0;
      const segment = group.segments.find((entry) => {
        total += entry.value;
        return yValue <= total;
      });
      if (!segment) return hideTooltip(canvas);
      title = group.label;
      rows = [{ color: segment.color, label: segment.label, value: segment.value }];
    } else if (payload.kind === 'stackedArea') {
      const xs = Array.from(new Set(payload.series.flatMap((entry) => entry.points.map((point) => point.x))));
      const anchor = xs.reduce((best, value) => Math.abs(xPixel(value) - x) < Math.abs(xPixel(best) - x) ? value : best);
      title = payload.options.xMode === 'time' ? formatX(anchor, payload.options) : String(anchor);
      rows = payload.series
        .map((entry) => ({ color: entry.color, label: entry.label, value: entry.points.find((point) => point.x === anchor)?.y || 0 }))
        .sort((left, right) => right.value - left.value);
    } else {
      const points = payload.series.flatMap((entry) => entry.points.map((point) => ({ entry, point })));
      const hit = points.reduce((best, candidate) => {
        const distance = Math.hypot(xPixel(candidate.point.x) - x, yPixel(candidate.point.y) - y);
        return !best || distance < best.distance ? { ...candidate, distance } : best;
      }, null);
      if (!hit || hit.distance > 16) return hideTooltip(canvas);
      title = hit.point.label ? `${hit.entry.label} · ${hit.point.label}` : hit.entry.label;
      const yLabels = payload.options.yLabels || [];
      const withRange = (value, low, high) => (isFiniteNumber(low) && isFiniteNumber(high)
        ? `${formatExact(value)} (IQR ${formatExact(low)} to ${formatExact(high)})` : null);
      rows = [
        { color: hit.entry.color, label: 'X', value: hit.point.x, xAxis: true, text: withRange(hit.point.x, hit.point.xLo, hit.point.xHi) ?? undefined },
        yLabels.length
          ? { color: hit.entry.color, label: 'Row', text: yLabels[Math.round(hit.point.y)] }
          : { color: hit.entry.color, label: 'Y', value: hit.point.y, text: withRange(hit.point.y, hit.point.lo, hit.point.hi) ?? undefined },
      ];
    }
    const tip = tooltip(canvas);
    tip.textContent = '';
    tip.appendChild(el('div', 'chart-tooltip-title', title));
    const list = el('div', 'chart-tooltip-list');
    rows.forEach((row) => {
      const item = el('div', 'chart-tooltip-row');
      const label = el('div', 'chart-tooltip-label');
      const swatch = el('span', 'legend-swatch');
      swatch.style.background = row.color;
      label.appendChild(swatch);
      label.appendChild(el('span', null, row.label));
      item.appendChild(label);
      const value = row.text ?? (row.xAxis && payload.options.xMode === 'time'
        ? formatX(row.value, payload.options)
        : formatExact(row.value, !row.xAxis && payload.options.yClampPct ? '%' : ''));
      item.appendChild(el('div', 'chart-tooltip-value', value));
      list.appendChild(item);
    });
    tip.appendChild(list);
    placeTooltip(tip, rect, x, y);
  });
  canvas._valueTooltipInstalled = true;
}

// A single document listener closes open export menus and tooltips on outside clicks. Listeners bound
// per widget would keep every replaced report section, canvases included, alive after each re-render.
let outsideClickCloserInstalled = false;

function installOutsideClickCloser() {
  if (outsideClickCloserInstalled) return;
  outsideClickCloserInstalled = true;
  document.addEventListener('click', (event) => {
    document.querySelectorAll('.export-menu-host.open').forEach((host) => {
      if (host.contains(event.target)) return;
      host.classList.remove('open');
      host.querySelectorAll(':scope > .export-menu').forEach((menu) => { menu.hidden = true; });
      host.querySelectorAll(':scope > [aria-haspopup="menu"]').forEach((trigger) => trigger.setAttribute('aria-expanded', 'false'));
    });
    document.querySelectorAll('.chart-tooltip:not([hidden])').forEach((tip) => {
      if (!tip.parentElement.contains(event.target)) tip.hidden = true;
    });
  });
}

function installHeatmapTooltip(canvas) {
  if (canvas._heatmapTooltipInstalled || !canvas.parentElement) return;
  canvas.addEventListener('mouseleave', () => hideTooltip(canvas));
  canvas.addEventListener('mousemove', (event) => {
    const payload = canvas._chartPayload;
    if (payload?.kind !== 'heatmap') return hideTooltip(canvas);
    const rect = canvas.getBoundingClientRect();
    const x = event.clientX - rect.left;
    const y = event.clientY - rect.top;
    const { cellHeight, cellWidth, left, plotHeight, plotWidth, top } = payload.layout;
    if (x < left || x >= left + plotWidth || y >= top + plotHeight) return hideTooltip(canvas);
    const column = payload.columns[Math.floor((x - left) / cellWidth)];
    let title = 'All mutators';
    let rows = [{ label: 'Total', text: formatExact(payload.totals[column] ?? 0) }];
    if (y >= top) {
      const entry = payload.series[Math.floor((y - top) / cellHeight)];
      const point = entry.points.find((candidate) => candidate.x === column);
      title = entry.label;
      rows = point
        ? [{ label: 'Value', text: `${formatExact(point.y, '%')}` }, { label: 'Count', text: point.label || '' }]
        : [{ label: 'Value', text: 'no data in this window' }];
    }
    const tip = tooltip(canvas);
    tip.textContent = '';
    tip.appendChild(el('div', 'chart-tooltip-title', `${title} · ${formatElapsed(column)}`));
    const list = el('div', 'chart-tooltip-list');
    rows.forEach((row) => {
      const item = el('div', 'chart-tooltip-row');
      item.appendChild(el('div', 'chart-tooltip-label', row.label));
      item.appendChild(el('div', 'chart-tooltip-value', row.text));
      list.appendChild(item);
    });
    tip.appendChild(list);
    placeTooltip(tip, rect, x, y);
  });
  canvas._heatmapTooltipInstalled = true;
}

function installDistributionTooltip(canvas) {
  if (canvas._distributionTooltipInstalled || !canvas.parentElement) return;
  canvas.addEventListener('mouseleave', () => hideTooltip(canvas));
  canvas.addEventListener('mousemove', (event) => {
    const payload = canvas._distributionPayload;
    if (!payload?.hitboxes?.length) return hideTooltip(canvas);
    const rect = canvas.getBoundingClientRect();
    const x = event.clientX - rect.left;
    const y = event.clientY - rect.top;
    const hit = payload.hitboxes.find((entry) => x >= entry.x0 && x <= entry.x1 && y >= entry.y0 && y <= entry.y1);
    if (!hit) return hideTooltip(canvas);
    const format = payload.mode === 'pct' ? ((value) => fmtPct(value, 2)) : formatShortNumber;
    const tip = tooltip(canvas);
    tip.textContent = '';
    tip.appendChild(el('div', 'chart-tooltip-title', hit.label));
    const table = el('table');
    [['Min', hit.min], ['Q1', hit.q1], ['Median', hit.median], ['Q3', hit.q3], ['Max', hit.max], ['Samples', hit.count]].forEach(([name, value]) => {
      const tr = el('tr');
      tr.appendChild(el('td', null, name));
      tr.appendChild(el('td', null, name === 'Samples' ? fmtInt(value) : format(value)));
      table.appendChild(tr);
    });
    tip.appendChild(table);
    placeTooltip(tip, rect, x, y);
  });
  canvas._distributionTooltipInstalled = true;
}

function exportPayload(frame) {
  const { spec } = frame;
  return {
    groups: spec.groups,
    kind: spec.kind,
    options: spec.options,
    rows: spec.rows,
    series: spec.series,
  };
}

function renderCanvasChart(canvas, rawSpec = {}) {
  if (!canvas) return null;
  const spec = normalizeSpec(rawSpec);
  // Give turned fuzzer names under a distribution the height they need.
  const turnedLabels = distributionLabels(spec, canvas.getBoundingClientRect().width);
  if (canvas.id !== 'chartModalCanvas') {
    canvas.style.height = turnedLabels.rotate ? `${220 + turnedLabels.bottom - CHART_PAD.distribution[2]}px`
      : (spec.kind === 'bar' ? '340px' : (spec.kind === 'hbar' ? `${Math.max(140, spec.rows.length * 24 + 56)}px` : (spec.options.yLabels?.length ? `${Math.max(340, spec.options.yLabels.length * 26 + 70)}px` : (spec.kind === 'heatmap' ? `${Math.max(200, spec.series.length * 22 + 130)}px` : ''))));
  }
  const prepared = prepareCanvas(canvas);
  if (!hasRenderableData(spec)) {
    canvas._chartPayload = null;
    drawNoData(prepared.ctx, prepared.width, prepared.height, rawSpec.emptyMessage || 'No data');
    return null;
  }
  if (spec.kind === 'heatmap') {
    canvas._chartPayload = drawHeatmap(prepared, spec);
    installHeatmapTooltip(canvas);
    return { kind: 'heatmap', series: spec.series };
  }
  const frame = makeFrame(canvas, spec);
  if (frame.plotWidth <= 0 || frame.plotHeight <= 0) {
    canvas._chartPayload = null;
    drawNoData(frame.ctx, frame.width, frame.height, rawSpec.emptyMessage || 'No data');
    return null;
  }
  drawFrame(frame);
  MARK_RENDERERS[spec.kind]?.(frame);
  const payload = JSON.parse(JSON.stringify(exportPayload(frame)));
  canvas._chartPayload = { ...payload, left: frame.left, plotHeight: frame.plotHeight, plotWidth: frame.plotWidth, top: frame.top, xMax: frame.xMax, xMin: frame.xMin, yMax: frame.yMax, yMin: frame.yMin };
  if (spec.kind === 'line') installLineTooltip(canvas);
  if (['bar', 'hbar', 'stackedBar', 'stackedArea', 'scatter'].includes(spec.kind)) installValueTooltip(canvas);
  if (spec.kind === 'distribution') installDistributionTooltip(canvas);
  return payload;
}

function renderLegend(host, series = [], { hidden = null, onToggle = null } = {}) {
  if (!host) return;
  host.textContent = '';
  series.forEach((entry, index) => {
    const off = Boolean(hidden?.has(labelFor(entry, index)));
    const item = el('div', off ? 'legend-item off' : 'legend-item');
    if (onToggle) {
      // A legend entry switches its series off and on again.
      item.tabIndex = 0;
      item.setAttribute('role', 'button');
      item.setAttribute('aria-pressed', String(!off));
      item.addEventListener('click', () => onToggle(labelFor(entry, index)));
      item.addEventListener('keydown', (event) => {
        if (event.key === 'Enter' || event.key === ' ') {
          event.preventDefault();
          onToggle(labelFor(entry, index));
        }
      });
    }
    const swatch = el('span', 'legend-swatch');
    swatch.style.background = colorFor(entry, index);
    item.appendChild(swatch);
    item.appendChild(el('span', 'legend-text', labelFor(entry, index)));
    host.appendChild(item);
  });
}

/**
 * Create a select element bound to a change callback.
 */
export function createSelect(options, value, onChange, className = 'select') {
  const select = document.createElement('select');
  select.className = className;
  options.forEach(([optionValue, label]) => {
    const option = document.createElement('option');
    option.value = optionValue;
    option.textContent = label;
    option.selected = optionValue === value;
    select.appendChild(option);
  });
  select.addEventListener('change', () => onChange(select.value));
  return select;
}

function downloadBlob(blob, fileName) {
  const link = document.createElement('a');
  const url = URL.createObjectURL(blob);
  link.href = url;
  link.download = fileName;
  link.click();
  window.setTimeout(() => URL.revokeObjectURL(url), 0);
}

function canvasBlob(canvas, type = 'image/png', quality) {
  return new Promise((resolve) => canvas.toBlob((blob) => resolve(blob), type, quality));
}

function safeComputedStyle(node) {
  return node instanceof Element ? getComputedStyle(node) : null;
}

function opaqueColor(color, fallback) {
  const value = String(color || '').trim();
  if (!value || value === 'transparent' || value === 'rgba(0, 0, 0, 0)') return fallback;
  return value;
}

function drawRoundedRect(ctx, x, y, width, height, radius = 0) {
  if (radius <= 0) {
    ctx.fillRect(x, y, width, height);
    return;
  }
  const r = Math.min(radius, width / 2, height / 2);
  ctx.beginPath();
  ctx.moveTo(x + r, y);
  ctx.lineTo(x + width - r, y);
  ctx.quadraticCurveTo(x + width, y, x + width, y + r);
  ctx.lineTo(x + width, y + height - r);
  ctx.quadraticCurveTo(x + width, y + height, x + width - r, y + height);
  ctx.lineTo(x + r, y + height);
  ctx.quadraticCurveTo(x, y + height, x, y + height - r);
  ctx.lineTo(x, y + r);
  ctx.quadraticCurveTo(x, y, x + r, y);
  ctx.closePath();
  ctx.fill();
}

function wrapCanvasText(ctx, text, maxWidth) {
  const value = String(text ?? '').replace(/\s+/g, ' ').trim();
  if (!value) return [''];
  const words = value.split(' ');
  const lines = [];
  let current = '';
  words.forEach((word) => {
    const candidate = current ? `${current} ${word}` : word;
    if (ctx.measureText(candidate).width <= maxWidth || !current) {
      current = candidate;
      return;
    }
    lines.push(current);
    current = word;
    while (ctx.measureText(current).width > maxWidth && current.length > 1) {
      let cut = current.length - 1;
      while (cut > 1 && ctx.measureText(`${current.slice(0, cut)}-`).width > maxWidth) cut -= 1;
      lines.push(`${current.slice(0, cut)}-`);
      current = current.slice(cut);
    }
  });
  if (current) lines.push(current);
  return lines;
}

function escapeLatex(value) {
  return String(value ?? '')
    .replace(/\\/g, '\\textbackslash{}')
    .replace(/([{}#$%&_])/g, '\\$1')
    .replace(/~/g, '\\textasciitilde{}')
    .replace(/\^/g, '\\textasciicircum{}');
}

function buildLatex(payload) {
  if (!payload?.kind || payload.kind === 'heatmap') return null;
  const lines = [
    '\\documentclass[tikz]{standalone}',
    '\\usepackage{pgfplots}',
    ...(payload.kind === 'distribution' ? ['\\usepgfplotslibrary{statistics}'] : []),
    '\\pgfplotsset{compat=1.18}',
    '\\begin{document}',
    '\\begin{tikzpicture}',
    '  \\begin{axis}[width=\\linewidth,height=0.58\\linewidth,grid=both,legend style={draw=none,fill=none,font=\\small}]',
  ];
  if (payload.kind === 'line' || payload.kind === 'stackedArea' || payload.kind === 'scatter') {
    (payload.series || []).forEach((entry) => {
      const coords = (entry.points || []).map((point) => `(${Number(point.x)},${Number(point.y)})`).join(' ');
      lines.push(`    \\addplot+[mark=${payload.kind === 'scatter' ? '*' : 'none'}] coordinates { ${coords} };`);
      lines.push(`    \\addlegendentry{${escapeLatex(entry.label)}}`);
    });
  } else if (payload.kind === 'bar' || payload.kind === 'hbar') {
    (payload.rows || []).forEach((row, index) => {
      lines.push(payload.kind === 'hbar'
        ? `    \\addplot+[xbar] coordinates { (${Number(row.value)},${index + 1}) };`
        : `    \\addplot+[ybar] coordinates { (${index + 1},${Number(row.value)}) };`);
      lines.push(`    \\addlegendentry{${escapeLatex(row.label)}}`);
    });
  } else if (payload.kind === 'stackedBar') {
    const segmentLabels = Array.from(new Set((payload.groups || []).flatMap((group) => group.segments.map((segment) => segment.label))));
    segmentLabels.forEach((label) => {
      const coords = payload.groups.map((group, index) => {
        const segment = group.segments.find((entry) => entry.label === label);
        return `(${index + 1},${Number(segment?.value || 0)})`;
      }).join(' ');
      lines.push(`    \\addplot+[ybar stacked] coordinates { ${coords} };`);
      lines.push(`    \\addlegendentry{${escapeLatex(label)}}`);
    });
  } else if (payload.kind === 'distribution') {
    (payload.rows || []).forEach((row, index) => {
      const sorted = row.values || [];
      lines.push(`    \\addplot+[boxplot prepared={lower whisker=${sorted[0]}, lower quartile=${quantile(sorted, 0.25)}, median=${quantile(sorted, 0.5)}, upper quartile=${quantile(sorted, 0.75)}, upper whisker=${sorted.at(-1)}}] coordinates {};`);
      lines.push(`    \\addlegendentry{${escapeLatex(row.label || `series ${index + 1}`)}}`);
    });
  }
  lines.push('  \\end{axis}', '\\end{tikzpicture}', '\\end{document}', '');
  return lines.join('\n');
}

function tableRows(element) {
  return Array.from(element.querySelectorAll('table tr'))
    .map((row) => Array.from(row.children).map((cell) => cell.textContent.trim()))
    .filter((row) => row.length);
}

function buildTableLatex(element) {
  const rows = tableRows(element);
  if (!rows.length) return null;
  const columnCount = Math.max(...rows.map((row) => row.length));
  return [
    '\\documentclass{standalone}',
    '\\begin{document}',
    `\\begin{tabular}{|${'l|'.repeat(columnCount)}}`,
    '\\hline',
    ...rows.flatMap((row) => [`${row.concat(new Array(columnCount - row.length).fill('')).map(escapeLatex).join(' & ')} \\\\`, '\\hline']),
    '\\end{tabular}',
    '\\end{document}',
    '',
  ].join('\n');
}

function bytesFromDataUrl(dataUrl) {
  const binary = window.atob((dataUrl.split(',', 2)[1] || ''));
  const bytes = new Uint8Array(binary.length);
  for (let index = 0; index < binary.length; index += 1) bytes[index] = binary.charCodeAt(index);
  return bytes;
}

function pdfBlob(jpegBytes, imageWidth, imageHeight) {
  const scale = Math.min((imageWidth >= imageHeight ? 792 : 612) / imageWidth, (imageWidth >= imageHeight ? 612 : 792) / imageHeight, 1);
  const pageWidth = Math.max(1, Math.round(imageWidth * scale));
  const pageHeight = Math.max(1, Math.round(imageHeight * scale));
  const enc = (value) => new TextEncoder().encode(value);
  const content = `q\n${pageWidth} 0 0 ${pageHeight} 0 0 cm\n/Im0 Do\nQ\n`;
  const objects = [
    [enc('<< /Type /Catalog /Pages 2 0 R >>')],
    [enc('<< /Type /Pages /Kids [3 0 R] /Count 1 >>')],
    [enc(`<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${pageWidth} ${pageHeight}] /Resources << /XObject << /Im0 4 0 R >> >> /Contents 5 0 R >>`)],
    [enc(`<< /Type /XObject /Subtype /Image /Width ${imageWidth} /Height ${imageHeight} /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /DCTDecode /Length ${jpegBytes.length} >>\nstream\n`), jpegBytes, enc('\nendstream')],
    [enc(`<< /Length ${content.length} >>\nstream\n${content}endstream`)],
  ];
  const chunks = [enc('%PDF-1.4\n')];
  const offsets = [0];
  let offset = chunks[0].length;
  objects.forEach((body, index) => {
    offsets.push(offset);
    const prefix = enc(`${index + 1} 0 obj\n`);
    const suffix = enc('\nendobj\n');
    chunks.push(prefix, ...body, suffix);
    offset += prefix.length + body.reduce((sum, chunk) => sum + chunk.length, 0) + suffix.length;
  });
  const rows = offsets.map((value, index) => (
    index === 0 ? '0000000000 65535 f \n' : `${String(value).padStart(10, '0')} 00000 n \n`
  ));
  chunks.push(enc(`xref\n0 ${rows.length}\n${rows.join('')}trailer\n<< /Size ${rows.length} /Root 1 0 R >>\nstartxref\n${offset}\n%%EOF\n`));
  return new Blob(chunks, { type: 'application/pdf' });
}

function canvasWithBackground(canvas, background = EXPORT_BACKGROUND) {
  const composed = document.createElement('canvas');
  composed.width = canvas.width || 1;
  composed.height = canvas.height || 1;
  const ctx = composed.getContext('2d');
  ctx.fillStyle = background;
  ctx.fillRect(0, 0, composed.width, composed.height);
  ctx.drawImage(canvas, 0, 0);
  return composed;
}

async function exportCanvas(canvas, fileName, format, handle = null) {
  if (!canvas) return false;
  const sourceCanvas = handle?.surface || canvas;
  if (format === 'csv') {
    const payload = handle?.payload || {};
    const rows = payload.series?.flatMap((series) => series.points.map((point) => ({
      fuzzer: series.id, fuzzer_label: series.label, x: point.x, y: point.y,
      lo: point.lo, hi: point.hi,
    }))) || payload.rows?.flatMap((row) => (row.values || [row.value]).map((value) => ({
      fuzzer: row.id, fuzzer_label: row.label, y: value,
    }))) || payload.groups?.flatMap((group) => group.segments.map((segment) => ({
      fuzzer: segment.id, fuzzer_label: segment.label, x: group.label, y: segment.value,
    }))) || [];
    downloadBlob(new Blob([buildCsv(
      ['fuzzer', 'fuzzer_label', 'x', 'y', 'lo', 'hi'].map((key) => ({ key })), rows,
    )], { type: 'text/csv' }), `${fileName || 'chart'}.csv`);
    return true;
  }
  if (format === 'latex') {
    const latex = buildLatex(handle?.payload);
    if (!latex) return false;
    downloadBlob(new Blob([latex], { type: 'application/x-tex' }), `${fileName || 'chart'}.tex`);
    return true;
  }
  if (format === 'pdf') {
    const pdfCanvas = canvasWithBackground(sourceCanvas);
    const dataUrl = pdfCanvas.toDataURL('image/jpeg', 0.96);
    downloadBlob(pdfBlob(bytesFromDataUrl(dataUrl), pdfCanvas.width || 1, pdfCanvas.height || 1), `${fileName || 'chart'}.pdf`);
    return true;
  }
  const blob = await canvasBlob(sourceCanvas, 'image/png');
  if (!blob) return false;
  downloadBlob(blob, `${fileName || 'chart'}.png`);
  return true;
}

function extractTableModel(element) {
  const tables = element?.matches?.('table') ? [element] : Array.from(element?.querySelectorAll?.('table') || []);
  const table = tables[0];
  if (!table) return null;
  const rows = Array.from(table.querySelectorAll('tr')).map((row) => Array.from(row.children).map((cell) => {
    const style = safeComputedStyle(cell);
    const isHeader = cell.tagName.toLowerCase() === 'th';
    return {
      align: style?.textAlign || (isHeader ? 'center' : 'left'),
      background: opaqueColor(style?.backgroundColor, isHeader ? EXPORT_HEADER_BG : 'transparent'),
      bold: isHeader || Number(style?.fontWeight || 400) >= 600,
      color: isHeader ? EXPORT_MUTED_TEXT : EXPORT_TEXT,
      text: cell.textContent.trim(),
      vertical: Boolean(cell.querySelector?.('.matrix-col-label')),
    };
  })).filter((row) => row.length);
  return rows.length ? { rows, style: safeComputedStyle(table) } : null;
}

function renderElementToCanvas(element) {
  const model = extractTableModel(element);
  if (!model) return null;

  const dpr = window.devicePixelRatio || 1;
  const scratch = document.createElement('canvas');
  const measure = scratch.getContext('2d');
  const paddingX = 9;
  const paddingY = 7;
  const lineHeight = 16;
  const gap = 0;
  const border = EXPORT_BORDER;
  const tableBg = EXPORT_BACKGROUND;
  const columnCount = Math.max(...model.rows.map((row) => row.length));
  const widths = new Array(columnCount).fill(44);

  model.rows.forEach((row) => {
    row.forEach((cell, index) => {
      measure.font = `${cell.bold ? 700 : 400} 12px system-ui, -apple-system, Segoe UI, Roboto, sans-serif`;
      const textWidth = cell.vertical ? lineHeight : Math.ceil(measure.measureText(cell.text || '-').width);
      widths[index] = Math.max(widths[index], textWidth + paddingX * 2);
    });
  });

  const maxColumnWidth = 230;
  for (let index = 0; index < widths.length; index += 1) {
    widths[index] = Math.min(maxColumnWidth, Math.max(56, widths[index]));
  }

  const rowHeights = model.rows.map((row) => {
    let height = lineHeight + paddingY * 2;
    row.forEach((cell, index) => {
      measure.font = `${cell.bold ? 700 : 400} 12px system-ui, -apple-system, Segoe UI, Roboto, sans-serif`;
      if (cell.vertical) {
        height = Math.max(height, Math.ceil(measure.measureText(cell.text).width) + paddingY * 2);
        return;
      }
      const lines = wrapCanvasText(measure, cell.text || '-', widths[index] - paddingX * 2);
      height = Math.max(height, lines.length * lineHeight + paddingY * 2);
    });
    return height;
  });

  const outerPad = 12;
  const width = Math.ceil(widths.reduce((sum, value) => sum + value, 0) + outerPad * 2 + gap * (widths.length - 1));
  const height = Math.ceil(rowHeights.reduce((sum, value) => sum + value, 0) + outerPad * 2 + gap * (rowHeights.length - 1));
  const canvas = document.createElement('canvas');
  canvas.width = width * dpr;
  canvas.height = height * dpr;
  const ctx = canvas.getContext('2d');
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  ctx.fillStyle = tableBg;
  drawRoundedRect(ctx, 0, 0, width, height, 10);

  let y = outerPad;
  model.rows.forEach((row, rowIndex) => {
    let x = outerPad;
    const rowHeight = rowHeights[rowIndex];
    row.forEach((cell, colIndex) => {
      const cellWidth = widths[colIndex];
      const bg = opaqueColor(cell.background, rowIndex === 0 ? EXPORT_HEADER_BG : 'transparent');
      if (bg !== 'transparent') {
        ctx.fillStyle = bg;
        ctx.fillRect(x, y, cellWidth, rowHeight);
      }
      ctx.strokeStyle = border;
      ctx.lineWidth = 1;
      ctx.strokeRect(x + 0.5, y + 0.5, cellWidth, rowHeight);

      ctx.font = `${cell.bold ? 700 : 400} 12px system-ui, -apple-system, Segoe UI, Roboto, sans-serif`;
      ctx.fillStyle = cell.color;
      if (cell.vertical) {
        ctx.save();
        ctx.translate(x + cellWidth / 2, y + rowHeight - paddingY);
        ctx.rotate(-Math.PI / 2);
        ctx.textAlign = 'left';
        ctx.textBaseline = 'middle';
        ctx.fillText(cell.text, 0, 0);
        ctx.restore();
        x += cellWidth + gap;
        return;
      }
      ctx.textBaseline = 'top';
      const lines = wrapCanvasText(ctx, cell.text || '-', cellWidth - paddingX * 2);
      const textX = cell.align === 'right'
        ? x + cellWidth - paddingX
        : (cell.align === 'center' ? x + cellWidth / 2 : x + paddingX);
      ctx.textAlign = cell.align === 'right' ? 'right' : (cell.align === 'center' ? 'center' : 'left');
      lines.forEach((line, lineIndex) => {
        ctx.fillText(line, textX, y + paddingY + lineIndex * lineHeight);
      });
      x += cellWidth + gap;
    });
    y += rowHeight + gap;
  });
  return canvas;
}

/**
 * Write table rows as CSV with one column per column key; a missing value is an empty field.
 */
export function buildCsv(columns, rows) {
  const field = (value) => {
    if (value === null || value === undefined) return '';
    const text = String(value);
    return /[",\r\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
  };
  return [columns.map((column) => field(column.key)), ...rows.map((row) => columns.map((column) => field(row[column.key])))]
    .map((line) => line.join(',')).join('\r\n') + '\r\n';
}

function buildTableCsv(element) {
  const table = element.matches?.('table') ? element : element.querySelector?.('table');
  if (!table) return '';
  const headings = Array.from(table.querySelectorAll('thead th')).map((cell) => cell.textContent.trim());
  const bodyRows = Array.from(table.querySelectorAll('tbody tr'));
  const withFuzzer = bodyRows.some((tr) => tr.dataset?.fuzzerId);
  const columns = [
    ...(withFuzzer ? [{ key: 'fuzzer' }, { key: 'fuzzer_label' }] : []),
    ...headings.map((label, index) => ({ key: label || `column_${index + 1}` })),
  ];
  const rows = bodyRows.map((tr) => {
    const cells = Array.from(tr.children).map((cell) => cell.textContent.trim());
    const row = { fuzzer: tr.dataset?.fuzzerId || '', fuzzer_label: tr.dataset?.fuzzerLabel || '' };
    headings.forEach((label, index) => { row[label || `column_${index + 1}`] = cells[index] || ''; });
    return row;
  });
  return buildCsv(columns, rows);
}

async function exportElement(element, fileName, format) {
  if (format === 'csv') {
    downloadBlob(new Blob([buildTableCsv(element)], { type: 'text/csv' }), `${fileName || 'table'}.csv`);
    return true;
  }
  if (format === 'latex') {
    const latex = buildTableLatex(element);
    if (latex) {
      downloadBlob(new Blob([latex], { type: 'application/x-tex' }), `${fileName || 'table'}.tex`);
      return true;
    }
  }
  const canvas = renderElementToCanvas(element);
  if (!canvas) return false;
  return exportCanvas(canvas, fileName || 'table', format);
}

function installExportMenu(triggerButton, onSelect, formats = EXPORT_FORMATS) {
  const host = triggerButton.parentElement;
  host.classList.add('export-menu-host');
  const menu = el('div', 'export-menu');
  formats.forEach(([value, label]) => {
    const option = el('button', 'export-menu-item', label);
    option.type = 'button';
    option.addEventListener('click', async () => {
      menu.hidden = true;
      host.classList.remove('open');
      try {
        await onSelect(value);
      } catch (error) {
        console.error('Export failed:', error);
      }
    });
    menu.appendChild(option);
  });
  menu.hidden = true;
  host.appendChild(menu);
  triggerButton.textContent = 'Export';
  triggerButton.setAttribute('aria-haspopup', 'menu');
  triggerButton.addEventListener('click', (event) => {
    event.preventDefault();
    event.stopPropagation();
    const open = menu.hidden;
    menu.hidden = !open;
    host.classList.toggle('open', open);
    triggerButton.setAttribute('aria-expanded', String(open));
  });
  installOutsideClickCloser();
}

/**
 * Attach an export menu to an arbitrary table-like element.
 */
export function installElementExportMenu(triggerButton, element, fileName) {
  installExportMenu(triggerButton, (format) => exportElement(element, typeof fileName === 'function' ? fileName() : fileName, format),
    [...EXPORT_FORMATS, ['csv', 'Csv']]);
}

/**
 * Create a standard canvas chart card.
 */
/**
 * Open a chart large over the page, with its legend and hover values.
 */
function openChartModal(spec, title, subtitle) {
  const modal = byId('chartModal');
  const canvas = byId('chartModalCanvas');
  if (!modal || !canvas) return;
  if (!modal.dataset.bound) {
    const close = () => modal.classList.add('hidden');
    byId('chartModalClose')?.addEventListener('click', close);
    modal.addEventListener('click', (event) => {
      if (event.target === modal) close();
    });
    document.addEventListener('keydown', (event) => {
      if (event.key === 'Escape') close();
    });
    modal.dataset.bound = '1';
  }
  byId('chartModalTitle').textContent = title;
  byId('chartModalSubtitle').textContent = subtitle;
  // The canvas takes its size from the layout, so the modal is shown before drawing.
  modal.classList.remove('hidden');
  renderCanvasChart(canvas, spec);
  renderLegend(byId('chartModalLegend'), spec.legendSeries || spec.series || []);
}

export function makeCanvasCard({ title, subtitle = '', withLegend = false, exportName = 'chart' }) {
  const card = fromTemplate('tplCanvasCard');
  const titleEl = part(card, 'title');
  const subtitleEl = part(card, 'subtitle');
  const canvas = part(card, 'canvas');
  canvas.addEventListener('click', () => {
    if (canvas._chartSpec?.kind && canvas._chartSpec.kind !== 'distribution') {
      openChartModal(canvas._chartSpec, titleEl.textContent, subtitleEl.textContent);
    }
  });
  part(card, 'zoom').addEventListener('click', () => {
    if (canvas._chartSpec?.kind) openChartModal(canvas._chartSpec, titleEl.textContent, subtitleEl.textContent);
  });
  const exportHandle = { payload: null, surface: null };
  const legend = part(card, 'legend');
  titleEl.textContent = title;
  subtitleEl.textContent = subtitle;
  legend.hidden = !withLegend;
  let currentExportName = exportName;
  installExportMenu(part(card, 'download'), (format) => exportCanvas(canvas, currentExportName, format, exportHandle),
    [...EXPORT_FORMATS, ['csv', 'Csv']]);
  return {
    canvas,
    card,
    exportHandle,
    legend,
    setExportName(nextName) { currentExportName = nextName; },
    setSubtitle(nextSubtitle) { subtitleEl.textContent = nextSubtitle || ''; },
    setTitle(nextTitle) { titleEl.textContent = nextTitle; },
    subtitleEl,
    titleEl,
  };
}

function updateCanvasExportSurface(canvas, legend) {
  if (!canvas || !legend || legend.hidden || !legend.childElementCount) {
    return null;
  }
  const legendItems = Array.from(legend.querySelectorAll('.legend-item'));
  if (!legendItems.length) {
    return null;
  }
  const gap = 12;
  const dpr = window.devicePixelRatio || 1;
  const paddingX = 12;
  const paddingTop = 8;
  const paddingBottom = 10;
  const rowHeight = 18;
  const ctxMeasure = document.createElement('canvas').getContext('2d');
  ctxMeasure.font = FONT;
  const rows = [];
  let currentRow = [];
  let currentWidth = 0;
  legendItems.forEach((item, index) => {
    const label = item.querySelector('.legend-text')?.textContent || '';
    const swatchColor = item.querySelector('.legend-swatch')?.style.background || theme().text;
    const itemWidth = 10 + 6 + ctxMeasure.measureText(label).width + (currentRow.length ? gap : 0);
    if (currentRow.length && currentWidth + itemWidth > (canvas.width / dpr) - paddingX * 2) {
      rows.push(currentRow);
      currentRow = [];
      currentWidth = 0;
    }
    currentRow.push({ color: swatchColor, label });
    currentWidth += 10 + 6 + ctxMeasure.measureText(label).width + (currentRow.length > 1 ? gap : 0);
    if (index === legendItems.length - 1 && currentRow.length) rows.push(currentRow);
  });
  const cssWidth = canvas.width / dpr;
  const cssHeight = canvas.height / dpr;
  const legendHeight = paddingTop + rows.length * rowHeight + paddingBottom;
  const exportCanvasEl = document.createElement('canvas');
  exportCanvasEl.width = Math.round(cssWidth * dpr);
  exportCanvasEl.height = Math.round((cssHeight + legendHeight) * dpr);
  const exportCtx = exportCanvasEl.getContext('2d');
  exportCtx.setTransform(dpr, 0, 0, dpr, 0, 0);
  exportCtx.drawImage(canvas, 0, 0, cssWidth, cssHeight);
  exportCtx.font = FONT;
  exportCtx.textBaseline = 'middle';
  rows.forEach((row, rowIndex) => {
    let x = paddingX;
    const y = cssHeight + paddingTop + rowIndex * rowHeight + rowHeight / 2;
    row.forEach((entry) => {
      exportCtx.fillStyle = entry.color;
      exportCtx.fillRect(x, y - 5, 10, 10);
      exportCtx.strokeStyle = 'rgba(255,255,255,.14)';
      exportCtx.strokeRect(x, y - 5, 10, 10);
      x += 16;
      exportCtx.fillStyle = theme().text;
      exportCtx.fillText(entry.label, x, y);
      x += ctxMeasure.measureText(entry.label).width + gap;
    });
  });
  return exportCanvasEl;
}

/**
 * Create a standard matrix or table card.
 */
export function makeMatrixCard({ title, subtitle = '', csv = null }) {
  const card = fromTemplate('tplMatrixCard');
  const titleEl = part(card, 'title');
  const subtitleEl = part(card, 'subtitle');
  const body = part(card, 'body');
  titleEl.textContent = title;
  subtitleEl.textContent = subtitle;
  let currentExportName = title.toLowerCase().replace(/[^a-z0-9]+/g, '-');
  installExportMenu(part(card, 'download'), (format) => {
    if (format !== 'csv') return exportElement(body, currentExportName, format);
    downloadBlob(new Blob([csv ? buildCsv(csv.columns, csv.rows) : buildTableCsv(body)], { type: 'text/csv' }), `${currentExportName}.csv`);
    return true;
  }, [...EXPORT_FORMATS, ['csv', 'Csv']]);
  return {
    body,
    card,
    setExportName(nextName) { currentExportName = nextName; },
    setSubtitle(nextSubtitle) { subtitleEl.textContent = nextSubtitle || ''; },
    setTitle(nextTitle) { titleEl.textContent = nextTitle; },
  };
}

function cellContent(kind, value) {
  if (value == null) return document.createTextNode('-');
  if (kind === 'int') return document.createTextNode(fmtInt(value));
  if (kind === 'float') return document.createTextNode(fmt(value, 2));
  if (kind === 'pct') return document.createTextNode(fmtPct(value, 2));
  if (kind === 'short') return document.createTextNode(formatShortNumber(value));
  if (kind === 'code') return el('code', 'mono', String(value));
  if (kind === 'link') return typeof value === 'string' ? aLink(value, value) : aLink(String(value.label || value.href), String(value.href));
  return document.createTextNode(String(value));
}

/**
 * Render a generic data table.
 */
export function renderDataTable(host, columns, rows) {
  host.textContent = '';
  if (!rows?.length) {
    host.appendChild(el('div', 'matrix-empty', 'No data.'));
    return;
  }
  const table = el('table', 'table data-table');
  const thead = el('thead');
  const headerRow = el('tr');
  (columns || []).forEach((column) => {
    const th = el('th', NUMERIC_KINDS.has(column.kind) ? 'num' : null, column.label);
    th.title = String(column.tooltip || column.label || '');
    headerRow.appendChild(th);
  });
  thead.appendChild(headerRow);
  table.appendChild(thead);
  const tbody = el('tbody');
  rows.forEach((row) => {
    const tr = el('tr');
    if (row.fuzzer) {
      tr.dataset ??= {};
      tr.dataset.fuzzerId = row.fuzzer;
      tr.dataset.fuzzerLabel = row.fuzzer_label || row.fuzzer;
    }
    (columns || []).forEach((column) => {
      const td = el('td', NUMERIC_KINDS.has(column.kind) ? 'num' : null);
      td.appendChild(cellContent(column.kind, row[column.key]));
      tr.appendChild(td);
    });
    tbody.appendChild(tr);
  });
  table.appendChild(tbody);
  host.appendChild(table);
}

/**
 * Render a chart card from a declarative chart specification.
 */
export function renderChartCard(card, spec = {}) {
  if (!card || !spec) return;
  if (card.canvas) {
    card.canvas._chartCard = card;
    card.canvas._chartSpec = spec;
    card.canvas.classList.toggle('zoomable', spec.kind !== 'distribution');
  }
  if (spec.title !== undefined) card.setTitle?.(spec.title);
  if (spec.subtitle !== undefined) card.setSubtitle?.(spec.subtitle);
  if (spec.exportName !== undefined) card.setExportName?.(spec.exportName);
  card.hiddenSeries = card.hiddenSeries || new Set();
  const drawn = card.hiddenSeries.size && spec.series
    ? { ...spec, series: spec.series.filter((entry, index) => !card.hiddenSeries.has(labelFor(entry, index))) }
    : spec;
  if (card.canvas && spec.kind && card.exportHandle) card.exportHandle.payload = renderCanvasChart(card.canvas, drawn);
  else if (card.canvas && spec.kind) renderCanvasChart(card.canvas, drawn);
  if (card.legend && spec.legend !== false) {
    renderLegend(card.legend, spec.legendSeries || spec.series || [], {
      hidden: card.hiddenSeries,
      onToggle: spec.series?.length > 1 ? (label) => {
        if (!card.hiddenSeries.delete(label)) card.hiddenSeries.add(label);
        renderChartCard(card, spec);
      } : null,
    });
  }
  if (card.canvas && card.exportHandle) card.exportHandle.surface = updateCanvasExportSurface(card.canvas, card.legend);
}

export function redrawCharts() {
  document.querySelectorAll('canvas').forEach((canvas) => {
    if (canvas._chartCard && canvas._chartSpec) renderChartCard(canvas._chartCard, canvas._chartSpec);
  });
}

/**
 * Render a matrix card from matrix data.
 */
export function renderMatrixCard(card, matrixData, options = {}) {
  if (!card) return;
  if (options.title !== undefined) card.setTitle?.(options.title);
  if (options.subtitle !== undefined) card.setSubtitle?.(options.subtitle);
  if (options.exportName !== undefined) card.setExportName?.(options.exportName);
  renderMatrixTable(card.body, matrixData, options);
}

function matrixStyle(value, maxValue, tint) {
  if (!isFiniteNumber(value) || value <= 0 || !isFiniteNumber(maxValue) || maxValue <= 0) return '';
  return `background:${tint.replace('ALPHA', (0.10 + 0.55 * (value / maxValue)).toFixed(3))}; font-weight:700;`;
}

function matrixText(value, options) {
  if (typeof options.formatValue === 'function') return String(options.formatValue(value));
  if (options.formatter === 'pct') return `${fmt(value, 1)}%`;
  if (options.formatter === 'float') return fmt(value, options.fractionDigits ?? 3);
  return fmtInt(value);
}

/**
 * Render a generic fuzzer-by-fuzzer matrix table.
 */
export function renderMatrixTable(host, matrixData, options = {}) {
  host.textContent = '';
  if (!matrixData?.fuzzers?.length || !matrixData?.matrix?.length) {
    host.appendChild(el('div', 'matrix-empty', options.emptyMessage || 'No data.'));
    return;
  }
  if (matrixData.note) host.appendChild(el('div', 'matrix-note muted small', matrixData.note));
  const labels = matrixData.fuzzers;
  const shown = (name) => options.labelForFuzzer?.(name) || name;
  const maxValue = isFiniteNumber(matrixData.max_value) ? Number(matrixData.max_value) : Math.max(0, ...matrixData.matrix.flat().map(number));
  const table = el('table', 'table matrix fuzzer-matrix');
  const thead = el('thead');
  const headerRow = el('tr');
  headerRow.appendChild(el('th', null, ''));
  // Column labels run upwards, so a column is as wide as its values and the matrix as a
  // whole stays readable next to the others.
  labels.forEach((label) => {
    const th = el('th', 'num');
    th.appendChild(el('span', 'matrix-col-label', shown(label)));
    headerRow.appendChild(th);
  });
  thead.appendChild(headerRow);
  table.appendChild(thead);
  const tbody = el('tbody');
  labels.forEach((rowLabel, rowIndex) => {
    const tr = el('tr');
    tr.dataset ??= {};
    tr.dataset.fuzzerId = rowLabel;
    tr.dataset.fuzzerLabel = shown(rowLabel);
    tr.appendChild(el('th', 'matrix-row-label', shown(rowLabel)));
    labels.forEach((colLabel, colIndex) => {
      const rawValue = (matrixData.matrix[rowIndex] || [])[colIndex];
      const unknown = !isFiniteNumber(rawValue);
      const value = unknown ? null : number(rawValue);
      const self = rowIndex === colIndex;
      const bound = (matrixData.cell_bounds?.[rowIndex] || [])[colIndex] || 'exact';
      const formatted = unknown ? '?' : matrixText(value, options);
      const text = bound === 'lower' ? `≥${formatted}`
        : bound === 'upper' ? `≤${formatted}`
        : bound === 'indeterminate' ? `~${formatted}`
        : formatted;
      const td = el('td', 'num');
      td.appendChild(el('div', null, self && options.allowSelfDash !== false ? '-' : text));
      td.style.cssText = self && options.allowSelfDash !== false
        ? 'background:#ffffff; color:#111827; font-weight:700;'
        : (!unknown && typeof options.styleForValue === 'function'
          ? options.styleForValue(value, { colIndex, colLabel, matrixData, maxValue, rowIndex, rowLabel })
          : (!unknown ? matrixStyle(value, maxValue, options.tint || 'rgba(120,180,255,ALPHA)') : ''));
      td.title = self && options.allowSelfDash !== false
        ? `${rowLabel}: same row`
        : `${rowLabel} - ${colLabel}: ${unknown ? 'unknown' : text}`;
      tr.appendChild(td);
    });
    tbody.appendChild(tr);
  });
  table.appendChild(tbody);
  host.appendChild(table);
}
