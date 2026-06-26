using System;
using System.Collections.Generic;
using System.IO;
using UnityEngine;

namespace FrostlineCore
{
    [ExecuteAlways]
    public sealed class FrostlinePlayableSlice : MonoBehaviour
    {
        private const int MapWidth = 42;
        private const int MapHeight = 24;
        private const float AutoTickSeconds = 0.55f;

        private enum TileKind
        {
            Sky,
            FrozenEarth,
            Coal,
            Empty,
            TimberFloor,
            Ladder,
            Furnace,
            Vent,
            Storage,
            Research,
            Bed,
            Water
        }

        private enum HiddenEvent
        {
            None,
            PotteryCache,
            IcePocket,
            OldBones,
            StaleAir,
            RuinedBeacon
        }

        private sealed class Worker
        {
            public string Name = "";
            public string Profession = "";
            public string TextureKey = "";
            public Vector2 Position;
            public Vector2 Target;
            public string Task = "待命";
            public float Phase;
        }

        private sealed class TileOrder
        {
            public int X;
            public int Y;
            public string Type = "";
            public int Progress;
        }

        private readonly TileKind[,] tiles = new TileKind[MapWidth, MapHeight];
        private readonly HiddenEvent[,] hiddenEvents = new HiddenEvent[MapWidth, MapHeight];
        private readonly List<TileOrder> orders = new List<TileOrder>();
        private readonly List<Worker> workers = new List<Worker>();
        private readonly List<string> eventLog = new List<string>();
        private readonly Dictionary<string, Texture2D> textures = new Dictionary<string, Texture2D>();
        private readonly Dictionary<string, Texture2D> solidTextures = new Dictionary<string, Texture2D>();

        private GUIStyle titleStyle;
        private GUIStyle subtitleStyle;
        private GUIStyle labelStyle;
        private GUIStyle smallStyle;
        private GUIStyle panelTitleStyle;
        private GUIStyle goldStyle;
        private GUIStyle buttonStyle;
        private GUIStyle selectedButtonStyle;
        private GUIStyle resourceStyle;
        private Font chineseFont;

        private string activeTool = "dig";
        private bool autoplay = true;
        private float tickTimer;
        private int tick;
        private int coal = 58;
        private int grain = 64;
        private int timber = 53;
        private int stone = 36;
        private int tools = 12;
        private int population = 8;
        private int support = 10;
        private float heat = 24f;
        private float air = 76f;
        private float smoke = 11f;
        private int researchProgress = 12;
        private Vector2Int selectedTile = new Vector2Int(16, 13);
        private bool initialized;

        private void OnEnable()
        {
            InitializeIfNeeded();
        }

        private void Update()
        {
            InitializeIfNeeded();
            if (!Application.isPlaying)
            {
                return;
            }

            float delta = Time.deltaTime;
            AnimateWorkers(delta);
            if (autoplay)
            {
                tickTimer += delta;
                if (tickTimer >= AutoTickSeconds)
                {
                    tickTimer = 0f;
                    StepSimulation();
                }
            }
        }

        private void OnGUI()
        {
            InitializeIfNeeded();
            EnsureStyles();

            float width = Mathf.Max(Screen.width, 1280);
            float height = Mathf.Max(Screen.height, 720);
            DrawBackdrop(width, height);
            DrawTopBar(width);
            Rect toolbarRect = new Rect(26, 104, width - 52, 48);
            DrawToolbar(toolbarRect);

            Rect gridOuter = new Rect(28, 170, width - 506, height - 254);
            Rect sidePanel = new Rect(width - 454, 170, 426, height - 194);
            DrawGridStage(gridOuter);
            DrawSidePanel(sidePanel);
            DrawEventLog(new Rect(28, height - 70, width - 506, 48));
            DrawHelpText(new Rect(34, height - 26, width - 68, 22));
        }

        private void InitializeIfNeeded()
        {
            if (initialized)
            {
                return;
            }

            initialized = true;
            LoadTextures();
            BuildMap();
            BuildWorkers();
            eventLog.Add("边关营地已接管：先开凿冻土，稳住土炉、烟道、粮仓与铺位。");
            eventLog.Add("提示：右侧现在是营地总览，不再显示无意义的调试地块检查。");
        }

        private void BuildMap()
        {
            for (int y = 0; y < MapHeight; y++)
            {
                for (int x = 0; x < MapWidth; x++)
                {
                    tiles[x, y] = y < 5 ? TileKind.Sky : TileKind.FrozenEarth;
                    hiddenEvents[x, y] = HiddenEvent.None;
                }
            }

            CarveRoom(3, 10, 17, 15);
            CarveRoom(3, 16, 18, 20);
            CarveRoom(19, 13, 24, 17);
            for (int y = 5; y <= 12; y++)
            {
                tiles[12, y] = TileKind.Ladder;
            }

            for (int x = 3; x <= 17; x++)
            {
                tiles[x, 15] = TileKind.TimberFloor;
            }
            for (int x = 3; x <= 18; x++)
            {
                tiles[x, 20] = TileKind.TimberFloor;
            }
            for (int x = 19; x <= 24; x++)
            {
                tiles[x, 17] = TileKind.TimberFloor;
            }

            tiles[7, 14] = TileKind.Furnace;
            tiles[13, 14] = TileKind.Research;
            tiles[5, 19] = TileKind.Storage;
            tiles[10, 19] = TileKind.Bed;
            tiles[22, 16] = TileKind.Vent;
            tiles[1, 21] = TileKind.Water;
            tiles[2, 21] = TileKind.Water;
            tiles[3, 21] = TileKind.Water;

            for (int x = 27; x <= 35; x++)
            {
                tiles[x, 13] = TileKind.Coal;
                tiles[x, 14] = TileKind.Coal;
            }

            hiddenEvents[25, 12] = HiddenEvent.PotteryCache;
            hiddenEvents[30, 16] = HiddenEvent.IcePocket;
            hiddenEvents[33, 11] = HiddenEvent.OldBones;
            hiddenEvents[36, 17] = HiddenEvent.StaleAir;
            hiddenEvents[38, 9] = HiddenEvent.RuinedBeacon;
        }

        private void CarveRoom(int left, int top, int right, int bottom)
        {
            for (int y = top; y <= bottom; y++)
            {
                for (int x = left; x <= right; x++)
                {
                    tiles[x, y] = TileKind.Empty;
                }
            }
        }

        private void BuildWorkers()
        {
            workers.Clear();
            AddWorker("巴图", "挖工", "digger", new Vector2(8, 14));
            AddWorker("梁", "匠作", "builder", new Vector2(11, 14));
            AddWorker("铁木儿", "搬运", "hauler", new Vector2(5, 18));
            AddWorker("哈达", "炉工", "worker_furnace", new Vector2(7, 13));
            AddWorker("纳兰", "研造", "researcher", new Vector2(13, 13));
            AddWorker("忽兰", "戍卒", "guard", new Vector2(20, 16));
            AddWorker("包", "厨役", "hauler", new Vector2(10, 18));
            AddWorker("苏德", "医工", "researcher", new Vector2(15, 18));
        }

        private void AddWorker(string name, string profession, string textureKey, Vector2 position)
        {
            workers.Add(new Worker
            {
                Name = name,
                Profession = profession,
                TextureKey = textureKey,
                Position = position,
                Target = position,
                Task = "待命",
                Phase = workers.Count * 0.8f
            });
        }

        private void StepSimulation()
        {
            tick++;
            heat = Mathf.Clamp(heat + 0.15f - smoke * 0.004f, 0f, 100f);
            air = Mathf.Clamp(air - 0.06f + (tiles[22, 16] == TileKind.Vent ? 0.11f : 0f), 0f, 100f);
            smoke = Mathf.Clamp(smoke + 0.08f - (tiles[22, 16] == TileKind.Vent ? 0.16f : 0.03f), 0f, 100f);

            if (researchProgress < 100)
            {
                researchProgress += 1;
                if (researchProgress == 100)
                {
                    eventLog.Add("研造完成：火工改良，土炉升级消耗降低。");
                }
            }

            AssignWorkers();
            ProcessOrders();
            while (eventLog.Count > 5)
            {
                eventLog.RemoveAt(0);
            }
        }

        private void AssignWorkers()
        {
            foreach (Worker worker in workers)
            {
                worker.Task = "巡检";
                worker.Target = worker.Position;
            }

            for (int i = 0; i < orders.Count && i < workers.Count; i++)
            {
                TileOrder order = orders[i];
                Worker worker = PickWorkerForOrder(order.Type, i);
                worker.Task = order.Type == "dig" ? "挖掘" : order.Type == "floor" ? "铺地" : "排烟";
                worker.Target = new Vector2(order.X, order.Y);
            }

            if (orders.Count == 0)
            {
                workers[3].Task = "看炉";
                workers[3].Target = new Vector2(7, 14);
                workers[4].Task = researchProgress >= 100 ? "整理图册" : "研造";
                workers[4].Target = new Vector2(13, 14);
            }
        }

        private Worker PickWorkerForOrder(string orderType, int index)
        {
            if (orderType == "dig")
            {
                return workers[0];
            }
            if (orderType == "floor")
            {
                return workers[1];
            }
            if (orderType == "vent")
            {
                return workers[5];
            }
            return workers[Mathf.Clamp(index, 0, workers.Count - 1)];
        }

        private void ProcessOrders()
        {
            for (int i = orders.Count - 1; i >= 0; i--)
            {
                TileOrder order = orders[i];
                order.Progress++;
                if (order.Progress < 3)
                {
                    continue;
                }

                if (order.Type == "dig")
                {
                    ResolveDig(order.X, order.Y);
                }
                else if (order.Type == "floor")
                {
                    if (timber > 0)
                    {
                        timber--;
                        tiles[order.X, order.Y] = TileKind.TimberFloor;
                        eventLog.Add("匠作铺设木地，通行范围扩大。");
                    }
                }
                else if (order.Type == "vent")
                {
                    if (stone > 0)
                    {
                        stone--;
                        tiles[order.X, order.Y] = TileKind.Vent;
                        smoke = Mathf.Max(0, smoke - 4f);
                        eventLog.Add("烟道接通，浊烟开始外排。");
                    }
                }

                orders.RemoveAt(i);
            }
        }

        private void ResolveDig(int x, int y)
        {
            TileKind old = tiles[x, y];
            tiles[x, y] = TileKind.Empty;
            if (old == TileKind.Coal)
            {
                coal += 5;
                eventLog.Add("挖到煤脉：煤 +5。");
            }
            else
            {
                stone += 1;
                eventLog.Add("完成冻土开凿：石 +1。");
            }

            HiddenEvent hiddenEvent = hiddenEvents[x, y];
            if (hiddenEvent != HiddenEvent.None)
            {
                ResolveHiddenEvent(hiddenEvent);
                hiddenEvents[x, y] = HiddenEvent.None;
            }
        }

        private void ResolveHiddenEvent(HiddenEvent hiddenEvent)
        {
            switch (hiddenEvent)
            {
                case HiddenEvent.PotteryCache:
                    grain += 8;
                    tools += 1;
                    eventLog.Add("发现封存陶匣：粮 +8，工具 +1。");
                    break;
                case HiddenEvent.IcePocket:
                    air -= 3f;
                    eventLog.Add("凿穿冰水袋：水汽涌入，空气下降。");
                    break;
                case HiddenEvent.OldBones:
                    eventLog.Add("发现旧兽骨：戍卒记录地层，后续可研造骨器。");
                    break;
                case HiddenEvent.StaleAir:
                    smoke += 8f;
                    air -= 8f;
                    eventLog.Add("打开放置已久的浊气腔：烟尘上升，空气下降。");
                    break;
                case HiddenEvent.RuinedBeacon:
                    timber += 4;
                    stone += 4;
                    eventLog.Add("找到旧烽燧残件：木 +4，石 +4。");
                    break;
            }
        }

        private void AnimateWorkers(float delta)
        {
            foreach (Worker worker in workers)
            {
                worker.Position = Vector2.Lerp(worker.Position, worker.Target, Mathf.Clamp01(delta * 3.2f));
                worker.Phase += delta;
            }
        }

        private void DrawBackdrop(float width, float height)
        {
            Rect screen = new Rect(0, 0, width, height);
            Fill(screen, new Color(0.035f, 0.030f, 0.022f));
            DrawTextureCrop("bg_cutaway", screen, 0.92f);
            Fill(screen, new Color(0.04f, 0.035f, 0.026f, 0.28f));
            Fill(new Rect(0, 0, width, 118), new Color(0.055f, 0.045f, 0.032f, 0.82f));
            Fill(new Rect(0, height - 88, width, 88), new Color(0.045f, 0.038f, 0.028f, 0.82f));
            Fill(new Rect(0, 0, 34, height), new Color(0.02f, 0.018f, 0.014f, 0.46f));
            Fill(new Rect(width - 34, 0, 34, height), new Color(0.02f, 0.018f, 0.014f, 0.46f));
            for (int i = 0; i < 16; i++)
            {
                float x = i * 138f - 60f;
                DrawLine(new Vector2(x, 110), new Vector2(x + 220, height), new Color(0.96f, 0.89f, 0.68f, 0.035f), 1.5f);
            }
        }

        private void DrawTopBar(float width)
        {
            GUI.Label(new Rect(30, 22, 420, 34), "霜线边关：元代边塞营地", titleStyle);
            GUI.Label(new Rect(32, 58, 520, 22), "侧剖沙盘 | 挖掘 | 建造 | 供热 | 排烟 | 居民职业", subtitleStyle);

            float x = Mathf.Max(520, width - 750);
            DrawResourceBadge(new Rect(x, 28, 82, 48), "时刻", tick.ToString());
            DrawResourceBadge(new Rect(x + 92, 28, 82, 48), "人口", population + "/" + support);
            DrawResourceBadge(new Rect(x + 184, 28, 82, 48), "煤", coal.ToString());
            DrawResourceBadge(new Rect(x + 276, 28, 82, 48), "粮", grain.ToString());
            DrawResourceBadge(new Rect(x + 368, 28, 82, 48), "木", timber.ToString());
            DrawResourceBadge(new Rect(x + 460, 28, 82, 48), "石", stone.ToString());
            DrawResourceBadge(new Rect(x + 552, 28, 82, 48), "工具", tools.ToString());
        }

        private void DrawResourceBadge(Rect rect, string label, string value)
        {
            Fill(rect, new Color(0.07f, 0.105f, 0.09f, 0.96f));
            DrawTextureFit("ui_resource_frame", rect.Expanded(5f), 0.48f);
            Stroke(rect, new Color(0.55f, 0.46f, 0.32f, 0.8f), 1f);
            GUI.Label(new Rect(rect.x + 9, rect.y + 6, rect.width - 18, 18), label, smallStyle);
            GUI.Label(new Rect(rect.x + 9, rect.y + 23, rect.width - 18, 22), value, resourceStyle);
        }

        private void DrawToolbar(Rect rect)
        {
            ToolButton(new Rect(rect.x, rect.y, 112, 40), "dig", "挖掘");
            ToolButton(new Rect(rect.x + 122, rect.y, 112, 40), "floor", "铺地");
            ToolButton(new Rect(rect.x + 244, rect.y, 112, 40), "vent", "烟道");
            ToolButton(new Rect(rect.x + 366, rect.y, 112, 40), "research", "研造");
            ToolButton(new Rect(rect.x + 488, rect.y, 112, 40), "upgrade", "升级");
            ToolButton(new Rect(rect.x + 610, rect.y, 112, 40), "population", "人口");
        }

        private void ToolButton(Rect rect, string tool, string label)
        {
            bool selected = activeTool == tool;
            DrawTextureFit("ui_tool_button_frame", rect.Expanded(5f), selected ? 0.70f : 0.42f);
            if (GUI.Button(rect, label, selected ? selectedButtonStyle : buttonStyle))
            {
                activeTool = tool;
                if (tool == "research")
                {
                    researchProgress = Mathf.Min(100, researchProgress + 8);
                    eventLog.Add("下达研造：火工、排烟与冻土工法推进。");
                }
                else if (tool == "population")
                {
                    TryAcceptPopulation();
                }
            }
        }

        private void TryAcceptPopulation()
        {
            if (population < support && grain >= 6)
            {
                population++;
                grain -= 6;
                eventLog.Add("接纳流民一人：粮 -6，劳力增加。");
            }
            else
            {
                eventLog.Add("暂缓接纳：床位、粮或空气承载不足。");
            }
        }

        private void DrawGridStage(Rect outer)
        {
            DrawTextureCrop("bg_cutaway", outer, 0.58f);
            Fill(outer, new Color(0.045f, 0.040f, 0.030f, 0.38f));
            Stroke(outer, new Color(0.68f, 0.54f, 0.32f, 0.82f), 2f);

            float tile = Mathf.Floor(Mathf.Min(outer.width / MapWidth, outer.height / MapHeight));
            Vector2 origin = new Vector2(outer.x + (outer.width - tile * MapWidth) * 0.5f, outer.y + (outer.height - tile * MapHeight) * 0.5f);

            DrawSurfaceProps(origin, tile);

            for (int y = 0; y < MapHeight; y++)
            {
                for (int x = 0; x < MapWidth; x++)
                {
                    DrawTile(new Rect(origin.x + x * tile, origin.y + y * tile, tile, tile), x, y);
                }
            }

            DrawRoomFrames(origin, tile);
            DrawOrders(origin, tile);
            DrawWorkers(origin, tile);
            HandleGridInput(origin, tile);
        }

        private void DrawSurfaceProps(Vector2 origin, float tile)
        {
            DrawTextureFit("surface_hut", new Rect(origin.x + 2 * tile, origin.y + 0.3f * tile, 5.8f * tile, 4.8f * tile), 0.48f);
            DrawTextureFit("timber_support", new Rect(origin.x + 15 * tile, origin.y + 1.3f * tile, 5.2f * tile, 3.5f * tile), 0.36f);
            DrawTextureFit("timber_support", new Rect(origin.x + 26 * tile, origin.y + 1.3f * tile, 5.2f * tile, 3.5f * tile), 0.36f);
            DrawTextureFit("watchtower", new Rect(origin.x + 33 * tile, origin.y - 0.1f * tile, 5.2f * tile, 5.3f * tile), 0.42f);
        }

        private void DrawTile(Rect rect, int x, int y)
        {
            TileKind kind = tiles[x, y];
            switch (kind)
            {
                case TileKind.Sky:
                    Fill(rect, new Color(0.10f, 0.16f, 0.18f, 0.22f));
                    break;
                case TileKind.FrozenEarth:
                    Fill(rect, new Color(0.25f, 0.19f, 0.13f, 0.56f));
                    if ((x + y) % 3 == 0)
                    {
                        DrawTextureCrop("frozen_earth", rect, 0.34f);
                    }
                    break;
                case TileKind.Coal:
                    Fill(rect, new Color(0.08f, 0.07f, 0.06f, 0.86f));
                    DrawTextureCrop("coal", rect, 0.68f);
                    break;
                case TileKind.Empty:
                    Fill(rect, new Color(0.32f, 0.22f, 0.14f, 0.50f));
                    break;
                case TileKind.TimberFloor:
                    Fill(rect, new Color(0.30f, 0.20f, 0.12f, 0.62f));
                    DrawTextureCrop("floor", rect, 0.92f);
                    break;
                case TileKind.Ladder:
                    Fill(rect, new Color(0.18f, 0.13f, 0.09f, 0.48f));
                    DrawTextureFit("ladder", rect, 0.92f);
                    break;
                case TileKind.Furnace:
                    Fill(rect, new Color(0.30f, 0.17f, 0.09f, 0.68f));
                    DrawTextureFit("furnace", rect.Expanded(20f), 0.95f);
                    DrawHeatHalo(rect);
                    break;
                case TileKind.Vent:
                    Fill(rect, new Color(0.17f, 0.14f, 0.10f, 0.60f));
                    DrawTextureFit("vent", rect.Expanded(14f), 0.95f);
                    break;
                case TileKind.Storage:
                    Fill(rect, new Color(0.27f, 0.18f, 0.10f, 0.62f));
                    DrawTextureFit("storage", rect.Expanded(18f), 0.92f);
                    break;
                case TileKind.Research:
                    Fill(rect, new Color(0.25f, 0.18f, 0.12f, 0.62f));
                    DrawTextureFit("research", rect.Expanded(18f), 0.92f);
                    break;
                case TileKind.Bed:
                    Fill(rect, new Color(0.26f, 0.17f, 0.11f, 0.62f));
                    DrawTextureFit("bed", rect.Expanded(10f), 0.9f);
                    break;
                case TileKind.Water:
                    Fill(rect, new Color(0.10f, 0.30f, 0.34f, 0.66f));
                    DrawTextureCrop("water", rect, 0.86f);
                    break;
            }

            if (hiddenEvents[x, y] != HiddenEvent.None && (kind == TileKind.FrozenEarth || kind == TileKind.Coal))
            {
                DrawEventHint(rect, hiddenEvents[x, y]);
            }

            Stroke(rect, new Color(0.04f, 0.035f, 0.025f, 0.46f), 1f);
        }

        private void DrawHeatHalo(Rect rect)
        {
            float pulse = 0.12f + Mathf.Sin(Time.realtimeSinceStartup * 3f) * 0.035f;
            Fill(rect.Expanded(28f), new Color(1f, 0.42f, 0.12f, pulse));
        }

        private void DrawEventHint(Rect rect, HiddenEvent hiddenEvent)
        {
            Color color = hiddenEvent == HiddenEvent.IcePocket ? new Color(0.5f, 0.85f, 1f, 0.55f) :
                hiddenEvent == HiddenEvent.StaleAir ? new Color(0.55f, 0.48f, 0.38f, 0.55f) :
                new Color(0.92f, 0.63f, 0.26f, 0.55f);
            Fill(new Rect(rect.x + rect.width * 0.36f, rect.y + rect.height * 0.36f, rect.width * 0.28f, rect.height * 0.28f), color);
            string textureKey = hiddenEvent == HiddenEvent.IcePocket ? "cold_air" :
                hiddenEvent == HiddenEvent.StaleAir ? "smoke" :
                hiddenEvent == HiddenEvent.RuinedBeacon ? "relic" :
                hiddenEvent == HiddenEvent.OldBones ? "fissure" : "relic";
            DrawTextureFit(textureKey, rect.Expanded(6f), 0.34f);
        }

        private void DrawRoomFrames(Vector2 origin, float tile)
        {
            DrawRoom(origin, tile, 3, 10, 17, 15);
            DrawRoom(origin, tile, 3, 16, 18, 20);
            DrawRoom(origin, tile, 19, 13, 24, 17);
            DrawTextureFit("lantern", RectForTile(origin, tile, 6, 10).Expanded(20f), 0.88f);
            DrawTextureFit("lantern", RectForTile(origin, tile, 14, 10).Expanded(20f), 0.88f);
            DrawTextureFit("grain_jars", RectForTile(origin, tile, 4, 18).Expanded(34f), 0.92f);
            DrawTextureFit("timber_rope", RectForTile(origin, tile, 11, 10).Expanded(24f), 0.82f);
            DrawTextureFit("smoke", RectForTile(origin, tile, 7, 12).Expanded(42f), Mathf.Clamp01(smoke / 35f));
        }

        private void DrawRoom(Vector2 origin, float tile, int left, int top, int right, int bottom)
        {
            Rect rect = new Rect(origin.x + left * tile, origin.y + top * tile, (right - left + 1) * tile, (bottom - top + 1) * tile);
            Fill(rect, new Color(0.72f, 0.43f, 0.20f, 0.08f));
            Stroke(rect, new Color(0.72f, 0.52f, 0.30f, 0.48f), 2f);
            DrawLine(new Vector2(rect.x, rect.y), new Vector2(rect.xMax, rect.y), new Color(0.75f, 0.55f, 0.33f, 0.50f), 3f);
            DrawLine(new Vector2(rect.x, rect.yMax), new Vector2(rect.xMax, rect.yMax), new Color(0.75f, 0.55f, 0.33f, 0.50f), 3f);
        }

        private void DrawOrders(Vector2 origin, float tile)
        {
            foreach (TileOrder order in orders)
            {
                Rect rect = RectForTile(origin, tile, order.X, order.Y);
                if (order.Type == "dig")
                {
                    DrawLine(new Vector2(rect.x + 5, rect.y + 5), new Vector2(rect.xMax - 5, rect.yMax - 5), new Color(1f, 0.83f, 0.26f), 2f);
                    DrawLine(new Vector2(rect.xMax - 5, rect.y + 5), new Vector2(rect.x + 5, rect.yMax - 5), new Color(1f, 0.83f, 0.26f), 2f);
                }
                else
                {
                    Stroke(rect.Contracted(3f), new Color(0.55f, 0.88f, 0.80f), 2f);
                }
            }

            Stroke(RectForTile(origin, tile, selectedTile.x, selectedTile.y).Expanded(2f), new Color(1f, 0.78f, 0.25f), 2f);
        }

        private void DrawWorkers(Vector2 origin, float tile)
        {
            foreach (Worker worker in workers)
            {
                Rect rect = new Rect(origin.x + worker.Position.x * tile - tile * 0.35f, origin.y + worker.Position.y * tile - tile * 1.1f + Mathf.Sin(worker.Phase * 4f) * 2f, tile * 1.7f, tile * 2.2f);
                DrawTextureFit(worker.TextureKey, rect, 0.95f);
                GUI.Label(new Rect(rect.x, rect.yMax - 4f, rect.width, 18f), worker.Name.Substring(0, 1), smallStyle);
            }
        }

        private void HandleGridInput(Vector2 origin, float tile)
        {
            Event current = Event.current;
            if (current.type == EventType.MouseDown && current.button == 0)
            {
                Vector2 local = current.mousePosition - origin;
                int x = Mathf.FloorToInt(local.x / tile);
                int y = Mathf.FloorToInt(local.y / tile);
                if (x >= 0 && y >= 0 && x < MapWidth && y < MapHeight)
                {
                    selectedTile = new Vector2Int(x, y);
                    ApplyTool(x, y);
                    current.Use();
                }
            }

            if (current.type == EventType.KeyDown)
            {
                if (current.keyCode == KeyCode.Space)
                {
                    StepSimulation();
                    current.Use();
                }
                else if (current.keyCode == KeyCode.A)
                {
                    autoplay = !autoplay;
                    current.Use();
                }
                else if (current.keyCode == KeyCode.D)
                {
                    activeTool = "dig";
                    current.Use();
                }
                else if (current.keyCode == KeyCode.B)
                {
                    activeTool = "floor";
                    current.Use();
                }
                else if (current.keyCode == KeyCode.V)
                {
                    activeTool = "vent";
                    current.Use();
                }
            }
        }

        private void ApplyTool(int x, int y)
        {
            if (activeTool == "dig" && (tiles[x, y] == TileKind.FrozenEarth || tiles[x, y] == TileKind.Coal))
            {
                AddOrder(x, y, "dig");
            }
            else if (activeTool == "floor" && tiles[x, y] == TileKind.Empty && timber > 0)
            {
                AddOrder(x, y, "floor");
            }
            else if (activeTool == "vent" && tiles[x, y] == TileKind.Empty && stone > 0)
            {
                AddOrder(x, y, "vent");
            }
            else if (activeTool == "upgrade")
            {
                heat += 3f;
                coal = Mathf.Max(0, coal - 2);
                eventLog.Add("土炉加固：煤 -2，供热提高。");
            }
        }

        private void AddOrder(int x, int y, string type)
        {
            foreach (TileOrder order in orders)
            {
                if (order.X == x && order.Y == y && order.Type == type)
                {
                    return;
                }
            }

            orders.Add(new TileOrder { X = x, Y = y, Type = type, Progress = 0 });
        }

        private void DrawSidePanel(Rect panel)
        {
            Fill(panel, new Color(0.045f, 0.075f, 0.055f, 0.98f));
            DrawTextureCrop("ui_event_panel_frame", panel.Contracted(4f), 0.18f);
            Stroke(panel, new Color(0.45f, 0.55f, 0.43f, 0.92f), 2f);
            DrawTextureFit("ui_top_bar_frame", new Rect(panel.x + 10, panel.y + 6, panel.width - 20, 44), 0.35f);

            GUI.Label(new Rect(panel.x + 22, panel.y + 22, panel.width - 44, 30), "边关总览", panelTitleStyle);
            GUI.Label(new Rect(panel.x + 22, panel.y + 58, panel.width - 44, 22), autoplay ? "自动推进中 | A 暂停 | 空格推进" : "已暂停 | A 自动 | 空格推进", subtitleStyle);

            float y = panel.y + 102;
            GUI.Label(new Rect(panel.x + 22, y, 180, 24), "生存压力", goldStyle);
            y += 30;
            DrawMeter(new Rect(panel.x + 22, y, panel.width - 44, 18), "热量", heat / 100f, new Color(0.95f, 0.50f, 0.18f));
            y += 28;
            DrawMeter(new Rect(panel.x + 22, y, panel.width - 44, 18), "空气", air / 100f, new Color(0.45f, 0.84f, 0.82f));
            y += 28;
            DrawMeter(new Rect(panel.x + 22, y, panel.width - 44, 18), "烟尘", smoke / 100f, new Color(0.64f, 0.56f, 0.45f));

            y += 46;
            GUI.Label(new Rect(panel.x + 22, y, 180, 24), "任务队列", goldStyle);
            y += 30;
            if (orders.Count == 0)
            {
                GUI.Label(new Rect(panel.x + 22, y, panel.width - 44, 22), "暂无命令：建议向右挖掘煤脉和隐藏事件。", labelStyle);
                y += 24;
            }
            else
            {
                foreach (TileOrder order in orders)
                {
                    string label = order.Type == "dig" ? "挖掘" : order.Type == "floor" ? "铺地" : "烟道";
                    GUI.Label(new Rect(panel.x + 22, y, panel.width - 44, 22), label + " (" + order.X + "," + order.Y + ") 进度 " + order.Progress + "/3", labelStyle);
                    y += 24;
                }
            }

            y += 18;
            GUI.Label(new Rect(panel.x + 22, y, 180, 24), "居民职业", goldStyle);
            y += 30;
            foreach (Worker worker in workers)
            {
                GUI.Label(new Rect(panel.x + 22, y, panel.width - 44, 22), worker.Name + "　" + worker.Profession + "　" + worker.Task, labelStyle);
                y += 22;
            }

            y += 18;
            GUI.Label(new Rect(panel.x + 22, y, 180, 24), "当前选中", goldStyle);
            y += 28;
            GUI.Label(new Rect(panel.x + 22, y, panel.width - 44, 44), TileSummary(selectedTile.x, selectedTile.y), labelStyle);
        }

        private void DrawMeter(Rect rect, string label, float value, Color color)
        {
            GUI.Label(new Rect(rect.x, rect.y - 2, 60, 20), label, smallStyle);
            Fill(new Rect(rect.x + 64, rect.y, rect.width - 64, rect.height), new Color(0.02f, 0.025f, 0.02f, 0.9f));
            Fill(new Rect(rect.x + 64, rect.y, (rect.width - 64) * Mathf.Clamp01(value), rect.height), color);
            Stroke(new Rect(rect.x + 64, rect.y, rect.width - 64, rect.height), new Color(0.65f, 0.58f, 0.43f, 0.65f), 1f);
        }

        private string TileSummary(int x, int y)
        {
            TileKind kind = tiles[x, y];
            string label = kind == TileKind.FrozenEarth ? "冻土" :
                kind == TileKind.Coal ? "煤脉" :
                kind == TileKind.Empty ? "开凿空腔" :
                kind == TileKind.TimberFloor ? "木地" :
                kind == TileKind.Ladder ? "梯道" :
                kind == TileKind.Furnace ? "土炉" :
                kind == TileKind.Vent ? "烟道" :
                kind == TileKind.Storage ? "仓储" :
                kind == TileKind.Research ? "研造案" :
                kind == TileKind.Bed ? "铺位" :
                kind == TileKind.Water ? "冰水" : "寒空";
            HiddenEvent hiddenEvent = hiddenEvents[x, y];
            string eventText = hiddenEvent == HiddenEvent.None ? "无明显异状" :
                hiddenEvent == HiddenEvent.PotteryCache ? "有封存物迹象" :
                hiddenEvent == HiddenEvent.IcePocket ? "有冰水袋迹象" :
                hiddenEvent == HiddenEvent.OldBones ? "有旧骨迹象" :
                hiddenEvent == HiddenEvent.StaleAir ? "有浊气腔风险" : "有旧烽燧残件";
            return "(" + x + "," + y + ") " + label + "\n" + eventText;
        }

        private void DrawEventLog(Rect rect)
        {
            Fill(rect, new Color(0.045f, 0.07f, 0.052f, 0.96f));
            DrawTextureCrop("ui_event_panel_frame", rect.Expanded(6f), 0.32f);
            Stroke(rect, new Color(0.48f, 0.42f, 0.30f, 0.85f), 1f);
            string latest = eventLog.Count == 0 ? "营地待命。" : eventLog[eventLog.Count - 1];
            GUI.Label(new Rect(rect.x + 14, rect.y + 13, rect.width - 28, 24), "事件：" + latest, labelStyle);
        }

        private void DrawHelpText(Rect rect)
        {
            GUI.Label(rect, "操作：点击地块下令 | 空格推进 | A 自动 | D 挖掘 | B 铺地 | V 烟道 | 右侧查看营地压力/任务/居民", smallStyle);
        }

        private void LoadTextures()
        {
            Load("frozen_earth", "tiles/tile_frozen_earth.png");
            Load("coal", "tiles/tile_coal_vein.png");
            Load("floor", "tiles/tile_timber_floor.png");
            Load("ladder", "tiles/tile_ladder.png");
            Load("water", "tiles/tile_water.png");
            Load("bed", "tiles/tile_bed.png");
            Load("furnace", "facilities/facility_earth_furnace.png");
            Load("vent", "facilities/facility_flue_vent.png");
            Load("storage", "facilities/facility_storage.png");
            Load("research", "facilities/facility_research_desk.png");
            Load("digger", "workers/worker_digger.png");
            Load("builder", "workers/worker_builder.png");
            Load("hauler", "workers/worker_hauler.png");
            Load("worker_furnace", "workers/worker_furnace_tender.png");
            Load("researcher", "workers/worker_researcher.png");
            Load("guard", "workers/worker_guard.png");
            Load("lantern", "props/prop_lantern.png");
            Load("grain_jars", "props/prop_grain_jars.png");
            Load("timber_rope", "props/prop_timber_rope_bundle.png");
            Load("coal_basket", "props/prop_coal_basket.png");
            Load("smoke", "overlays/overlay_smoke_puff.png");
            Load("cold_air", "overlays/overlay_cold_air.png");
            Load("fissure", "overlays/overlay_ice_fissure.png");
            Load("relic", "props/prop_hidden_relic.png");
            Load("surface_hut", "props/prop_surface_hut.png");
            Load("timber_support", "props/prop_timber_support.png");
            Load("watchtower", "props/prop_watchtower.png");
            Load("bg_cutaway", "backgrounds/bg_yuan_frontier_cutaway.png");
            Load("ui_top_bar_frame", "ui/ui_top_bar_frame.png");
            Load("ui_tool_button_frame", "ui/ui_tool_button_frame.png");
            Load("ui_resource_frame", "ui/ui_resource_counter_frame.png");
            Load("ui_event_panel_frame", "ui/ui_event_panel_frame.png");
        }

        private void Load(string key, string relativePath, string overrideKey = null)
        {
            string fullPath = Path.Combine(Application.dataPath, relativePath.Replace('/', Path.DirectorySeparatorChar));
            if (!File.Exists(fullPath))
            {
                return;
            }

            Texture2D texture = new Texture2D(2, 2, TextureFormat.RGBA32, false);
            texture.LoadImage(File.ReadAllBytes(fullPath));
            texture.filterMode = FilterMode.Bilinear;
            texture.wrapMode = TextureWrapMode.Clamp;
            textures[overrideKey ?? key] = texture;
            if (overrideKey == null)
            {
                textures[key] = texture;
            }
        }

        private void EnsureStyles()
        {
            if (titleStyle != null)
            {
                return;
            }

            chineseFont = Font.CreateDynamicFontFromOSFont(new[] { "Microsoft YaHei", "SimHei", "Arial" }, 16);
            titleStyle = MakeStyle(28, FontStyle.Bold, new Color(0.95f, 0.90f, 0.82f));
            subtitleStyle = MakeStyle(15, FontStyle.Bold, new Color(0.72f, 0.67f, 0.57f));
            labelStyle = MakeStyle(15, FontStyle.Bold, new Color(0.86f, 0.82f, 0.73f));
            smallStyle = MakeStyle(12, FontStyle.Bold, new Color(0.70f, 0.66f, 0.58f));
            panelTitleStyle = MakeStyle(26, FontStyle.Bold, new Color(0.96f, 0.91f, 0.82f));
            goldStyle = MakeStyle(18, FontStyle.Bold, new Color(0.96f, 0.74f, 0.30f));
            resourceStyle = MakeStyle(18, FontStyle.Bold, new Color(0.96f, 0.92f, 0.84f));
            buttonStyle = MakeButtonStyle(new Color(0.08f, 0.13f, 0.10f), new Color(0.90f, 0.86f, 0.76f));
            selectedButtonStyle = MakeButtonStyle(new Color(0.16f, 0.20f, 0.14f), new Color(1f, 0.82f, 0.36f));
        }

        private GUIStyle MakeStyle(int fontSize, FontStyle fontStyle, Color color)
        {
            GUIStyle style = new GUIStyle(GUI.skin.label)
            {
                font = chineseFont,
                fontSize = fontSize,
                fontStyle = fontStyle,
                wordWrap = true
            };
            style.normal.textColor = color;
            return style;
        }

        private GUIStyle MakeButtonStyle(Color background, Color textColor)
        {
            GUIStyle style = new GUIStyle(GUI.skin.button)
            {
                font = chineseFont,
                fontSize = 16,
                fontStyle = FontStyle.Bold,
                alignment = TextAnchor.MiddleCenter,
                normal =
                {
                    textColor = textColor,
                    background = Solid(background)
                },
                hover =
                {
                    textColor = Color.white,
                    background = Solid(background * 1.18f)
                },
                active =
                {
                    textColor = Color.white,
                    background = Solid(background * 1.35f)
                }
            };
            return style;
        }

        private Rect RectForTile(Vector2 origin, float tile, int x, int y)
        {
            return new Rect(origin.x + x * tile, origin.y + y * tile, tile, tile);
        }

        private void DrawTextureFit(string key, Rect rect, float alpha)
        {
            if (!textures.TryGetValue(key, out Texture2D texture) || texture == null)
            {
                return;
            }
            Color old = GUI.color;
            GUI.color = new Color(1f, 1f, 1f, alpha);
            GUI.DrawTexture(rect, texture, ScaleMode.ScaleToFit, true);
            GUI.color = old;
        }

        private void DrawTextureCrop(string key, Rect rect, float alpha)
        {
            if (!textures.TryGetValue(key, out Texture2D texture) || texture == null)
            {
                return;
            }
            Color old = GUI.color;
            GUI.color = new Color(1f, 1f, 1f, alpha);
            GUI.DrawTexture(rect, texture, ScaleMode.ScaleAndCrop, true);
            GUI.color = old;
        }

        private void Fill(Rect rect, Color color)
        {
            Color old = GUI.color;
            GUI.color = color;
            GUI.DrawTexture(rect, Texture2D.whiteTexture);
            GUI.color = old;
        }

        private void Stroke(Rect rect, Color color, float thickness)
        {
            Fill(new Rect(rect.x, rect.y, rect.width, thickness), color);
            Fill(new Rect(rect.x, rect.yMax - thickness, rect.width, thickness), color);
            Fill(new Rect(rect.x, rect.y, thickness, rect.height), color);
            Fill(new Rect(rect.xMax - thickness, rect.y, thickness, rect.height), color);
        }

        private void DrawLine(Vector2 start, Vector2 end, Color color, float thickness)
        {
            Matrix4x4 oldMatrix = GUI.matrix;
            Color oldColor = GUI.color;
            float angle = Mathf.Atan2(end.y - start.y, end.x - start.x) * Mathf.Rad2Deg;
            float length = Vector2.Distance(start, end);
            GUI.color = color;
            GUIUtility.RotateAroundPivot(angle, start);
            GUI.DrawTexture(new Rect(start.x, start.y - thickness * 0.5f, length, thickness), Texture2D.whiteTexture);
            GUI.matrix = oldMatrix;
            GUI.color = oldColor;
        }

        private Texture2D Solid(Color color)
        {
            string key = ColorUtility.ToHtmlStringRGBA(color);
            if (solidTextures.TryGetValue(key, out Texture2D texture))
            {
                return texture;
            }

            texture = new Texture2D(1, 1, TextureFormat.RGBA32, false);
            texture.SetPixel(0, 0, color);
            texture.Apply();
            solidTextures[key] = texture;
            return texture;
        }
    }

    internal static class RectExtensions
    {
        public static Rect Expanded(this Rect rect, float amount)
        {
            return new Rect(rect.x - amount, rect.y - amount, rect.width + amount * 2f, rect.height + amount * 2f);
        }

        public static Rect Contracted(this Rect rect, float amount)
        {
            return new Rect(rect.x + amount, rect.y + amount, rect.width - amount * 2f, rect.height - amount * 2f);
        }
    }
}
