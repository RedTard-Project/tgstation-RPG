// The transmutation window of the alchemical lab (modular_redtard/alchemy/transmutation/table.dm): the layout of TG's
// PersonalCrafting (search, mode tabs and groups on the left, recipe cards on the right) with two modes, transmutation
// and catalyzation. Texts are English with a Russian table below; the window reads the player's language (lang).
import { useState } from 'react';
import {
  Box,
  Button,
  Divider,
  Input,
  NoticeBox,
  Section,
  Stack,
  Tabs,
  Tooltip,
} from 'tgui-core/components';
import { createSearch } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Aspect = {
  name: string;
  desc: string;
};

type Recipe = {
  name: string;
  path: string;
  category: string;
  catalyst: string;
  inputs: string[];
  outputs: string[];
  materia: Aspect[];
  skill: string;
  note: string | null;
  sellable: boolean;
};

type CatalystInfo = {
  name: string;
  seed: string | null;
  difficulty: number;
};

type Data = {
  lang: string;
  recipes: Recipe[];
  step_titles: string[];
  catalyst_info: CatalystInfo[];
  catalysts: string[];
  craftability: Record<string, boolean>;
  seed: string | null;
  catalyst: string | null;
  steps: number[] | null;
  history: number[] | null;
  marks: (number | null)[] | null;
};

const RU: Record<string, string> = {
  Transmutation: 'Трансмутация',
  Catalyzation: 'Катализация',
  'Search in {0} recipes...': 'Поиск среди рецептов: {0}...',
  'All recipes': 'Все рецепты',
  'Can make only': 'Только доступные',
  'Stored catalysts': 'Катализаторы в лаборатории',
  None: 'Нет',
  'No recipes found.': 'Рецептов не найдено.',
  Catalyst: 'Катализатор',
  'not stored': 'нет в лаборатории',
  Skill: 'Навык',
  Consumes: 'Расходует',
  'Prima materia': 'Первоматерия',
  Produces: 'Даёт',
  'Sells for nothing.': 'Ничего не стоит на продажу.',
  Make: 'Сделать',
  'Make 5': 'Сделать 5',
  'Until it fails': 'Пока выходит',
  'Place a seed item on the lab to begin a catalyst.':
    'Положите на лабораторию исходный предмет, чтобы начать катализатор.',
  Seeds: 'Исходные предметы',
  'cannot be made': 'не делается',
  '{0} steps': 'шагов: {0}',
  'Making {0} from {1}': 'Делаю {0} из: {1}',
  'Add a step': 'Добавить шаг',
  'Current steps (click to clear)': 'Текущие шаги (щелчок — убрать)',
  'Last attempt': 'Последняя попытка',
  'No attempt yet.': 'Попыток ещё не было.',
  right: 'верно',
  'used elsewhere': 'есть, но на другом месте',
  'not used': 'не нужен',
  'Set every step, then use a catalyzing reagent on the lab. A wrong try uses up the reagent and lights the hints.':
    'Задайте все шаги и примените к лаборатории катализирующий реагент. Неверная попытка тратит реагент и подсвечивает подсказки.',
  'Take the seed back': 'Забрать исходный предмет',
  harmonize: 'гармонизировать',
  sanguinate: 'сангвинировать',
  raefy: 'разредить',
  platonize: 'платонизировать',
  distill: 'дистиллировать',
};

type Translate = (text: string, ...args: unknown[]) => string;

function useTr(): Translate {
  const { data } = useBackend<Data>();
  const russian = data.lang !== 'en';
  return (text, ...args) => {
    let result = (russian && RU[text]) || text;
    args.forEach((arg, index) => {
      result = result.replace(`{${index}}`, String(arg));
    });
    return result;
  };
}

const MARK_COLORS: Record<string, string> = {
  '1': 'good',
  '0': 'average',
  '-1': 'bad',
};

const markText = (mark: number | null) =>
  mark === 1 ? 'right' : mark === 0 ? 'used elsewhere' : 'not used';

enum MODE {
  transmutation,
  catalyzation,
}

export function RogueTransmutation(props) {
  const { data } = useBackend<Data>();
  const tr = useTr();
  const [mode, setMode] = useState(
    data.seed ? MODE.catalyzation : MODE.transmutation,
  );
  const [searchText, setSearchText] = useState('');
  const [category, setCategory] = useState<string | null>(null);
  const [craftableOnly, setCraftableOnly] = useState(false);

  const recipes = data.recipes || [];
  const craftability = data.craftability || {};
  const categories = [...new Set(recipes.map((recipe) => recipe.category))];
  const search = createSearch(searchText, (recipe: Recipe) => recipe.name);
  const shown = recipes.filter(
    (recipe) =>
      (searchText.length > 0 ? search(recipe) : true) &&
      (searchText.length > 0 || !category || recipe.category === category) &&
      (!craftableOnly || craftability[recipe.path]),
  );

  return (
    <Window width={700} height={720}>
      <Window.Content>
        <Stack fill>
          <Stack.Item width="200px">
            <Section fill>
              <Stack fill vertical justify="space-between">
                <Stack.Item>
                  <Input
                    autoFocus
                    expensive
                    placeholder={tr('Search in {0} recipes...', recipes.length)}
                    value={searchText}
                    onChange={(value) => {
                      setSearchText(value);
                      setMode(MODE.transmutation);
                    }}
                    fluid
                  />
                </Stack.Item>
                <Stack.Item>
                  <Tabs fluid textAlign="center">
                    <Tabs.Tab
                      selected={mode === MODE.transmutation}
                      onClick={() => setMode(MODE.transmutation)}
                    >
                      {tr('Transmutation')}
                    </Tabs.Tab>
                    <Tabs.Tab
                      selected={mode === MODE.catalyzation}
                      onClick={() => setMode(MODE.catalyzation)}
                    >
                      {tr('Catalyzation')}
                    </Tabs.Tab>
                  </Tabs>
                </Stack.Item>
                <Stack.Item grow m={-1} style={{ overflowY: 'auto' }}>
                  {mode === MODE.transmutation && (
                    <Tabs vertical>
                      <Tabs.Tab
                        selected={!category && searchText.length === 0}
                        onClick={() => {
                          setCategory(null);
                          setSearchText('');
                        }}
                      >
                        {tr('All recipes')} ({recipes.length})
                      </Tabs.Tab>
                      {categories.map((name) => (
                        <Tabs.Tab
                          key={name}
                          selected={
                            category === name && searchText.length === 0
                          }
                          onClick={() => {
                            setCategory(name);
                            setSearchText('');
                          }}
                        >
                          {name} (
                          {
                            recipes.filter((recipe) => recipe.category === name)
                              .length
                          }
                          )
                        </Tabs.Tab>
                      ))}
                    </Tabs>
                  )}
                </Stack.Item>
                <Stack.Item>
                  <Divider />
                  <Box bold mb={0.5}>
                    {tr('Stored catalysts')}
                  </Box>
                  <Box color="label" mb={1}>
                    {data.catalysts?.length
                      ? data.catalysts.join(', ')
                      : tr('None')}
                  </Box>
                  <Button.Checkbox
                    fluid
                    checked={craftableOnly}
                    onClick={() => setCraftableOnly(!craftableOnly)}
                  >
                    {tr('Can make only')}
                  </Button.Checkbox>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item grow my={-1}>
            <Box
              height="100%"
              pr={1}
              pt={1}
              mr={-1}
              style={{ overflowY: 'auto' }}
            >
              {mode === MODE.catalyzation ? (
                <CatalyzationContent />
              ) : shown.length > 0 ? (
                shown.map((recipe) => (
                  <RecipeCard
                    key={recipe.path}
                    recipe={recipe}
                    craftable={!!craftability[recipe.path]}
                    stored={(data.catalysts || []).includes(recipe.catalyst)}
                  />
                ))
              ) : (
                <NoticeBox m={1} p={1}>
                  {tr('No recipes found.')}
                </NoticeBox>
              )}
            </Box>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
}

type RecipeCardProps = {
  recipe: Recipe;
  craftable: boolean;
  stored: boolean;
};

function RecipeCard(props: RecipeCardProps) {
  const { act } = useBackend<Data>();
  const tr = useTr();
  const { recipe, craftable, stored } = props;
  return (
    <Section
      title={recipe.name}
      mb={1}
      buttons={
        <>
          <Button
            icon="flask"
            disabled={!craftable}
            onClick={() => act('craft', { path: recipe.path, amount: 1 })}
          >
            {tr('Make')}
          </Button>
          <Button
            disabled={!craftable}
            onClick={() => act('craft', { path: recipe.path, amount: 5 })}
          >
            {tr('Make 5')}
          </Button>
          <Button
            icon="repeat"
            disabled={!craftable}
            onClick={() => act('craft', { path: recipe.path, auto: 1 })}
          >
            {tr('Until it fails')}
          </Button>
        </>
      }
    >
      <Stack vertical fontSize="0.95em">
        <Stack.Item>
          <Box inline color="label">
            {tr('Catalyst')}:
          </Box>{' '}
          <Box inline color={stored ? 'good' : 'bad'}>
            {recipe.catalyst}
            {!stored && ` (${tr('not stored')})`}
          </Box>
          <Box inline color="label" ml={2}>
            {tr('Skill')}:
          </Box>{' '}
          {recipe.skill}
        </Stack.Item>
        {recipe.inputs.length > 0 && (
          <Stack.Item>
            <Box inline color="label">
              {tr('Consumes')}:
            </Box>{' '}
            {recipe.inputs.join(', ')}
          </Stack.Item>
        )}
        {recipe.materia.length > 0 && (
          <Stack.Item>
            <Box inline color="label">
              {tr('Prima materia')}:
            </Box>{' '}
            {recipe.materia.map((aspect, index) => (
              <Tooltip key={aspect.name} content={aspect.desc}>
                <Box inline color="violet" style={{ cursor: 'help' }}>
                  {aspect.name}
                  {index < recipe.materia.length - 1 && ', '}
                </Box>
              </Tooltip>
            ))}
          </Stack.Item>
        )}
        <Stack.Item>
          <Box inline color="label">
            {tr('Produces')}:
          </Box>{' '}
          {recipe.outputs.join(', ')}
        </Stack.Item>
        {!!recipe.note && (
          <Stack.Item color="average">{recipe.note}</Stack.Item>
        )}
        {!recipe.sellable && (
          <Stack.Item color="label" italic>
            {tr('Sells for nothing.')}
          </Stack.Item>
        )}
      </Stack>
    </Section>
  );
}

function CatalyzationContent(props) {
  const { act, data } = useBackend<Data>();
  const tr = useTr();
  const titles = data.step_titles || [];
  if (!data.seed || !data.steps) {
    return (
      <>
        <NoticeBox m={1} p={1}>
          {tr('Place a seed item on the lab to begin a catalyst.')}
        </NoticeBox>
        <Section title={tr('Seeds')}>
          {(data.catalyst_info || []).map((info) => (
            <Box key={info.name} mb={0.5}>
              <Box inline bold>
                {info.name}
              </Box>
              {' - '}
              {info.seed ? (
                <>
                  {info.seed}, {tr('{0} steps', info.difficulty)}
                </>
              ) : (
                <Box inline color="bad">
                  {tr('cannot be made')}
                </Box>
              )}
            </Box>
          ))}
        </Section>
      </>
    );
  }
  const history = data.history || [];
  const marks = data.marks || [];
  return (
    <Section
      title={tr('Making {0} from {1}', data.catalyst, data.seed)}
      buttons={
        <Button icon="eject" onClick={() => act('detach')}>
          {tr('Take the seed back')}
        </Button>
      }
    >
      <Box mb={1} color="label">
        {tr(
          'Set every step, then use a catalyzing reagent on the lab. A wrong try uses up the reagent and lights the hints.',
        )}
      </Box>
      <Box bold mb={0.5}>
        {tr('Add a step')}
      </Box>
      <Stack wrap mb={1}>
        {titles.map((title, index) => (
          <Stack.Item key={title}>
            <Button onClick={() => act('add_step', { id: index + 1 })}>
              {tr(title)}
            </Button>
          </Stack.Item>
        ))}
      </Stack>
      <Box bold mb={0.5}>
        {tr('Current steps (click to clear)')}
      </Box>
      <Stack wrap mb={1}>
        {data.steps.map((step, index) => (
          <Stack.Item key={index}>
            <Button
              disabled={!step}
              onClick={() => act('del_step', { id: index + 1 })}
            >
              {index + 1}. {step ? tr(titles[step - 1]) : '—'}
            </Button>
          </Stack.Item>
        ))}
      </Stack>
      <Box bold mb={0.5}>
        {tr('Last attempt')}
      </Box>
      {history.some((step) => !!step) ? (
        <Stack wrap>
          {history.map((step, index) => (
            <Stack.Item key={index}>
              <Tooltip content={tr(markText(marks[index]))}>
                <Box
                  px={1}
                  py={0.5}
                  backgroundColor={MARK_COLORS[String(marks[index])]}
                >
                  {index + 1}. {step ? tr(titles[step - 1]) : '—'}
                </Box>
              </Tooltip>
            </Stack.Item>
          ))}
        </Stack>
      ) : (
        <Box color="label">{tr('No attempt yet.')}</Box>
      )}
    </Section>
  );
}
