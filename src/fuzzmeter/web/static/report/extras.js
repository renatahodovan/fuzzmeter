/*
 * Copyright (c) 2026 Renata Hodovan, Akos Kiss.
 *
 * Licensed under the BSD 3-Clause License
 * <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
 * This file may not be copied, modified, or distributed except
 * according to those terms.
 */

/**
 * Renders user-provided extra report sections from plugin chart specs.
 */

import {
  el,
  fromTemplate,
  fuzzerColor,
  part,
} from './report-utils.js';
import {
  createSelect,
  makeCanvasCard,
  makeMatrixCard,
  renderChartCard,
  renderDataTable,
  renderMatrixTable,
} from './charts.js';
export const ALLOWED_CHART_TYPES = [
  'bar',
  'distribution',
  'hbar',
  'heatmap',
  'line',
  'matrix',
  'scatter',
  'stacked_area',
  'stacked_bar',
  'table',
];

function normalizeExtraSeries(series) {
  return (series || []).map((entry) => ({
    ...entry,
    color: entry.color_hint || fuzzerColor(entry.label || entry.id),
  }));
}

function normalizeBarRows(chart) {
  const rows = chart.rows?.length ? chart.rows : chart.series;
  return (rows || []).map((row) => ({
    label: row.label || row.id || row.fuzzer || row.name,
    hi: row.points?.[0]?.hi,
    lo: row.points?.[0]?.lo,
    value: row.value ?? row.y ?? row.values?.[0] ?? row.points?.at(-1)?.y,
    color: row.color_hint || row.color || fuzzerColor(row.label || row.id || row.fuzzer || row.name),
  }));
}

function normalizeStackedGroups(chart) {
  const series = normalizeExtraSeries(chart.series);
  const labels = Array.from(new Set(
    series.flatMap((entry) => (entry.points || []).map((point) => String(point.x))),
  ));
  return labels.map((label) => ({
    label,
    segments: series.map((entry) => {
      const point = (entry.points || []).find((candidate) => String(candidate.x) === label);
      return { label: entry.label, value: point?.y ?? 0, color: entry.color };
    }),
  }));
}

function createExtraChartCard(section, chart) {
  if (!ALLOWED_CHART_TYPES.includes(chart.type)) {
    return null;
  }
  if (chart.type === 'matrix') {
    const card = makeMatrixCard({ title: chart.title, subtitle: chart.subtitle || '' });
    return {
      card: card.card,
      render() {
        renderMatrixTable(card.body, chart.matrix || null);
      },
    };
  }
  if (chart.type === 'table') {
    const card = makeMatrixCard({ title: chart.title, subtitle: chart.subtitle || '', csv: { columns: chart.columns || [], rows: chart.rows || [] } });
    const render = () => renderDataTable(card.body, chart.columns || [], chart.rows || []);
    if (!chart.collapsed) return { card: card.card, render };
    // A large table that is rarely needed starts closed and is only built when opened.
    card.body.hidden = true;
    const toggle = el('button', 'btn', 'Show');
    toggle.type = 'button';
    toggle.addEventListener('click', () => {
      if (card.body.hidden && !card.body.firstChild) render();
      card.body.hidden = !card.body.hidden;
      toggle.textContent = card.body.hidden ? 'Show' : 'Hide';
    });
    card.card.querySelector('.chart-actions').prepend(toggle);
    return { card: card.card, render() {} };
  }

  const card = makeCanvasCard({
    title: chart.title,
    subtitle: chart.subtitle || '',
    withLegend: ['line', 'scatter', 'stacked_area', 'stacked_bar', 'bar'].includes(chart.type),
    exportName: `${section.id}-${chart.id}`,
  });
  const series = normalizeExtraSeries(chart.series);
  const percentAxis = chart.y_mode === 'percent';
  const xMode = chart.x_mode === 'time' ? 'time' : 'index';
  const options = { yTitle: chart.y_title || '', xMode, xScale: chart.x_scale || 'linear', xTitle: chart.x_title || '', yLabels: chart.y_labels || [], yScale: chart.y_scale || 'linear' };
  const handle = {
    card: card.card,
    render() {
      let spec = null;
      if (chart.type === 'line') {
        spec = { kind: 'line', series, options: { ...options, yClampPct: percentAxis } };
      } else if (chart.type === 'scatter') {
        spec = { kind: 'scatter', series, options: { ...options, yClampPct: percentAxis } };
      } else if (chart.type === 'stacked_area') {
        spec = { kind: 'stackedArea', series, options: { xMode, yClampPct: percentAxis, yMax: percentAxis ? 100 : undefined } };
      } else if (chart.type === 'bar' || chart.type === 'hbar') {
        const rows = normalizeBarRows(chart);
        spec = { kind: chart.type, rows, options: { compactLabels: section.id === 'grafl-mutators', xTitle: chart.x_title || '', integer: rows.every((row) => Number.isInteger(row.value)), yClampPct: percentAxis } };
      } else if (chart.type === 'stacked_bar') {
        spec = {
          groups: normalizeStackedGroups(chart),
          kind: 'stackedBar',
          legendSeries: series,
          options: { yClampPct: percentAxis, yMax: percentAxis ? 100 : undefined },
        };
      } else if (chart.type === 'heatmap') {
        spec = { kind: 'heatmap', series, totals: chart.rows || [], options: { xMode, xTitle: chart.x_title || '', yTitle: chart.y_title || '' } };
      } else if (chart.type === 'distribution') {
        spec = {
          kind: 'distribution',
          options: { mode: percentAxis ? 'pct' : 'abs' },
          rows: series.map((entry) => ({ color: entry.color, label: entry.label, values: entry.values || [] })),
        };
      }
      renderChartCard(card, spec);
    },
  };
  if (chart.y_scale_switch) {
    // Values that drop by orders of magnitude flatten on a linear axis, so the card offers both.
    card.card.querySelector('.chart-actions').prepend(createSelect([['linear', 'Linear y axis'], ['log', 'Logarithmic y axis']], options.yScale, (scale) => {
      options.yScale = scale;
      handle.render();
    }));
  }
  return handle;
}

export function renderExtraSections(host, extraSections) {
  (extraSections || []).forEach((section) => {
    const block = fromTemplate('tplReportBlock');
    const blockTitle = section.owner_fuzzer
      ? `${section.title} (${section.owner_fuzzer})`
      : section.title;
    part(block, 'title').textContent = blockTitle;
    part(block, 'subtitle').hidden = true;
    part(block, 'controls').hidden = true;

    const singleStackedArea = section.charts.length === 1 && section.charts[0]?.type === 'stacked_area';
    const gridClass = singleStackedArea
      ? 'block-grid-2'
      : (section.charts.length === 1 ? 'block-grid-1'
        : (section.charts.length === 2 ? 'block-grid-2' : 'block-grid-3'));
    const grid = part(block, 'body');
    grid.className = gridClass;
    const renderers = [];
    const chartCards = new Map();
    (section.charts || []).forEach((chart) => {
      const chartCard = createExtraChartCard(section, chart);
      if (!chartCard) return;
      if (chart.wide) chartCard.card.style.gridColumn = '1 / -1';
      grid.appendChild(chartCard.card);
      renderers.push(chartCard.render);
      chartCards.set(chart.id, chartCard);
    });
    if (section.id === 'grafl-mutators' && chartCards.has('mutator-usefulness-ratio') && chartCards.has('all-entry-share')) {
      const covCard = chartCards.get('mutator-usefulness-ratio');
      const allCard = chartCards.get('all-entry-share');
      allCard.card.hidden = true;
      const controls = part(block, 'controls');
      controls.hidden = false;
      controls.appendChild(createSelect([
        ['cov', '+cov entries'], ['all', 'All queue entries'],
      ], 'cov', (basis) => {
        covCard.card.hidden = basis !== 'cov';
        allCard.card.hidden = basis !== 'all';
        requestAnimationFrame(() => (basis === 'cov' ? covCard : allCard).render());
      }));
    }
    host.appendChild(block);
    requestAnimationFrame(() => {
      renderers.forEach((render) => render());
    });
  });
}
