document.documentElement.classList.add("js");

document.addEventListener("DOMContentLoaded", function () {
    var toggle = document.getElementById("navToggle");
    var nav = document.getElementById("siteNav");
    if (toggle && nav) {
        toggle.addEventListener("click", function () {
            nav.classList.toggle("open");
            toggle.setAttribute("aria-expanded", nav.classList.contains("open") ? "true" : "false");
        });
    }

    var textarea = document.getElementById("messageContent");
    var counter = document.getElementById("charCount");
    if (textarea && counter) {
        var updateCount = function () {
            counter.textContent = String(textarea.value.length);
        };
        textarea.addEventListener("input", updateCount);
        updateCount();
    }

    var reveals = document.querySelectorAll(".reveal");
    if ("IntersectionObserver" in window && reveals.length > 0) {
        var observer = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                if (entry.isIntersecting) {
                    entry.target.classList.add("in");
                    observer.unobserve(entry.target);
                }
            });
        }, {threshold: 0.12});
        reveals.forEach(function (item) {
            observer.observe(item);
        });
    } else {
        reveals.forEach(function (item) {
            item.classList.add("in");
        });
    }

    document.querySelectorAll("form[data-confirm]").forEach(function (form) {
        form.addEventListener("submit", function (event) {
            if (!window.confirm(form.getAttribute("data-confirm"))) {
                event.preventDefault();
            }
        });
    });

    var guestbookForm = document.getElementById("guestbookForm");
    if (guestbookForm) {
        guestbookForm.addEventListener("submit", function () {
            try {
                window.localStorage.setItem("cocktailsa-message-version", String(Date.now()));
            } catch (ignored) {
            }
        });
    }

    initMoodScene();
    initBackgroundDanmaku();
    initLiveMessages();
});

function initMoodScene() {
    var scene = document.getElementById("moodScene");
    var canvas = document.getElementById("moodCanvas");
    if (!scene || !canvas || !canvas.getContext) {
        return;
    }
    var ctx = canvas.getContext("2d");
    if (!ctx) {
        return;
    }
    var data = {
        mood: scene.getAttribute("data-mood") || "calm",
        shape: scene.getAttribute("data-shape") || "cube",
        speed: parseFloat(scene.getAttribute("data-speed")) || 24,
        line: parseFloat(scene.getAttribute("data-line")) || 1.8,
        fill: scene.getAttribute("data-fill") || "plain",
        aux: (scene.getAttribute("data-aux") || "ring").split(",").map(function (item) {
            return item.trim();
        }).filter(function (item) {
            return item.length > 0;
        }),
        accent: parseInt(scene.getAttribute("data-accent"), 10),
        intensity: parseFloat(scene.getAttribute("data-intensity")) || 0.35
    };
    if (isNaN(data.accent)) {
        data.accent = 1;
    }
    data.speed = Math.max(6, Math.min(45, data.speed));
    data.line = Math.max(1.2, Math.min(3.2, data.line));
    data.intensity = Math.max(0.2, Math.min(0.95, data.intensity));

    var shapes = createMoodShapes();
    var shape = shapes[data.shape] || shapes.cube;
    var reduced = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    var width = 1;
    var height = 1;
    var dpr = 1;
    var raf = 0;
    var running = false;
    var startTime = 0;

    function hasAux(name) {
        return data.aux.indexOf(name) >= 0;
    }

    function resize() {
        var rect = scene.getBoundingClientRect();
        width = Math.max(1, Math.round(rect.width));
        height = Math.max(1, Math.round(rect.height));
        dpr = Math.min(2, window.devicePixelRatio || 1);
        canvas.width = Math.round(width * dpr);
        canvas.height = Math.round(height * dpr);
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        render(reduced ? 0 : Math.max(0, performance.now() - startTime));
    }

    function drawAux(layer, t, cx, cy, scale, lw) {
        if (layer === "behind") {
            if (hasAux("base")) {
                ctx.save();
                var barH = Math.max(3, lw * 1.8);
                ctx.fillStyle = "#0b0b0b";
                ctx.fillRect(cx - scale * 0.94, cy + scale * 1.18, scale * 1.88, barH);
                ctx.fillStyle = "#d4d4cc";
                ctx.fillRect(cx - scale * 0.78, cy + scale * 1.18 + barH + 3, scale * 1.56, 3);
                ctx.restore();
            }
            if (hasAux("ring")) {
                ctx.save();
                ctx.lineWidth = Math.max(1, lw * 0.62);
                ctx.strokeStyle = "rgba(11,11,11,0.86)";
                ctx.beginPath();
                ctx.ellipse(cx, cy, scale * 1.44, scale * 0.52, -Math.PI / 7, 0, Math.PI * 2);
                ctx.stroke();
                ctx.strokeStyle = "rgba(11,11,11,0.28)";
                ctx.beginPath();
                ctx.ellipse(cx, cy, scale * 1.27, scale * 0.44, Math.PI / 7, 0, Math.PI * 2);
                ctx.stroke();
                ctx.restore();
            }
            if (hasAux("orbit")) {
                ctx.save();
                ctx.lineWidth = Math.max(1, lw * 0.58);
                ctx.strokeStyle = "rgba(11,11,11,0.72)";
                ctx.setLineDash([Math.max(4, scale * 0.055), Math.max(4, scale * 0.045)]);
                var phase = t * 0.00018;
                ctx.beginPath();
                ctx.ellipse(cx, cy, scale * 1.50, scale * 0.50, -Math.PI / 5 + phase, 0, Math.PI * 2);
                ctx.stroke();
                ctx.beginPath();
                ctx.ellipse(cx, cy, scale * 1.44, scale * 0.46, Math.PI / 4 - phase, 0, Math.PI * 2);
                ctx.stroke();
                ctx.restore();
            }
            if (hasAux("dots")) {
                ctx.save();
                ctx.fillStyle = "rgba(11,11,11,0.72)";
                var dotCount = 10 + data.accent * 2;
                for (var i = 0; i < dotCount; i++) {
                    var angle = i * 2.399 + t * 0.00007;
                    var radius = scale * (0.95 + (i % 3) * 0.17);
                    var x = cx + Math.cos(angle) * radius;
                    var y = cy + Math.sin(angle) * radius * 0.64;
                    var size = i % 3 === 0 ? 3 : 2;
                    ctx.fillRect(x - size / 2, y - size / 2, size, size);
                }
                ctx.restore();
            }
        } else {
            if (hasAux("ticks")) {
                ctx.save();
                ctx.strokeStyle = "#0b0b0b";
                ctx.lineWidth = Math.max(1, lw * 0.72);
                var tickCount = Math.max(3, data.accent + 3);
                var baseRadius = scale * 1.56;
                for (var i = 0; i < tickCount; i++) {
                    var angle = -Math.PI / 2 + i * (Math.PI * 2 / tickCount) + t * 0.00010;
                    var x1 = cx + Math.cos(angle) * baseRadius;
                    var y1 = cy + Math.sin(angle) * baseRadius * 0.58;
                    var x2 = cx + Math.cos(angle) * (baseRadius + Math.max(5, scale * 0.085));
                    var y2 = cy + Math.sin(angle) * (baseRadius + Math.max(5, scale * 0.085)) * 0.58;
                    ctx.beginPath();
                    ctx.moveTo(x1, y1);
                    ctx.lineTo(x2, y2);
                    ctx.stroke();
                }
                ctx.restore();
            }
            if (hasAux("satellites")) {
                ctx.save();
                var satCount = Math.max(2, data.accent);
                var rx = scale * 1.42;
                var ry = scale * 0.50;
                for (var i = 0; i < satCount; i++) {
                    var angle = t * 0.00030 + i * (Math.PI * 2 / satCount);
                    var x = cx + Math.cos(angle) * rx;
                    var y = cy + Math.sin(angle) * ry;
                    var size = Math.max(7, scale * 0.07);
                    ctx.save();
                    ctx.translate(x, y);
                    ctx.rotate(angle + Math.PI / 4);
                    ctx.fillStyle = i % 2 === 0 ? "#0b0b0b" : "#ffffff";
                    ctx.strokeStyle = "#0b0b0b";
                    ctx.lineWidth = Math.max(1, lw * 0.55);
                    ctx.fillRect(-size / 2, -size / 2, size, size);
                    ctx.strokeRect(-size / 2, -size / 2, size, size);
                    ctx.restore();
                }
                ctx.restore();
            }
        }
    }

    function render(elapsed) {
        if (width < 2 || height < 2) {
            return;
        }
        ctx.clearRect(0, 0, width, height);
        var cx = width / 2;
        var cy = height / 2;
        var scale = Math.min(width, height) * 0.23;
        var lw = data.line * Math.max(0.85, Math.min(1.35, scale / 112));
        var t = reduced ? 0 : elapsed;
        var intro = reduced ? 1 : Math.min(1, elapsed / 900);
        var ease = 1 - Math.pow(1 - intro, 3);
        var pulse = 1 + Math.sin(t * 0.0013) * (0.012 + data.intensity * 0.018);
        var rotX = -0.38 + Math.sin(t * 0.00032) * (0.10 + data.intensity * 0.12);
        var rotY = -0.62 + t * 0.001 * (Math.PI * 2 / data.speed) * 0.95;
        var rotZ = 0.12 + Math.cos(t * 0.00027) * 0.10;
        var zoom = (0.86 + 0.14 * ease) * pulse;

        ctx.save();
        ctx.lineJoin = "miter";
        ctx.lineCap = "butt";
        drawAux("behind", t, cx, cy, scale, lw);

        var rotated = shape.vertices.map(function (vertex) {
            return rotateMoodPoint(vertex, rotX, rotY, rotZ);
        });
        var projected = rotated.map(function (vertex) {
            return projectMoodPoint(vertex, cx, cy, scale * zoom);
        });

        if (data.fill === "wire") {
            var edgeData = shape.edges.map(function (edge) {
                var a = rotated[edge[0]];
                var b = rotated[edge[1]];
                return {
                    a: projected[edge[0]],
                    b: projected[edge[1]],
                    depth: (a[2] + b[2]) / 2
                };
            }).sort(function (a, b) {
                return a.depth - b.depth;
            });
            edgeData.forEach(function (edge) {
                var front = edge.depth > 0;
                ctx.beginPath();
                ctx.moveTo(edge.a[0], edge.a[1]);
                ctx.lineTo(edge.b[0], edge.b[1]);
                ctx.strokeStyle = front ? "rgba(11,11,11,0.9)" : "rgba(11,11,11,0.18)";
                ctx.lineWidth = front ? lw : Math.max(0.8, lw * 0.58);
                ctx.stroke();
            });
        } else {
            var faceData = shape.faces.map(function (face, index) {
                var pts = face.indices.map(function (i) {
                    return rotated[i];
                });
                var normal = moodNormal(pts);
                var depth = 0;
                pts.forEach(function (p) {
                    depth += p[2];
                });
                return {
                    face: face,
                    index: index,
                    points: face.indices.map(function (i) {
                        return projected[i];
                    }),
                    normal: normal,
                    depth: depth / pts.length,
                    visible: normal[2] > 0
                };
            }).filter(function (item) {
                return item.visible;
            }).sort(function (a, b) {
                return a.depth - b.depth;
            });
            faceData.forEach(function (item) {
                drawMoodFace(item, lw);
            });
        }
        ctx.restore();
        drawAux("front", t, cx, cy, scale, lw);
    }

    function drawMoodFace(item, lw) {
        var fill = "#ffffff";
        var stroke = "#0b0b0b";
        var strokeWidth = lw;
        if (data.fill === "gray") {
            var shade = Math.max(0, moodDot(item.normal, [-0.42, -0.62, 0.66]));
            var g = Math.round(238 - shade * 76);
            fill = "rgb(" + g + "," + g + "," + g + ")";
        } else if (data.fill === "checker") {
            fill = item.index % 2 === 0 ? "#ffffff" : "#0b0b0b";
        } else if (data.fill === "ink") {
            fill = "#0b0b0b";
            stroke = "#ffffff";
            strokeWidth = Math.max(0.8, lw * 0.72);
        }
        ctx.beginPath();
        item.points.forEach(function (point, index) {
            if (index === 0) {
                ctx.moveTo(point[0], point[1]);
            } else {
                ctx.lineTo(point[0], point[1]);
            }
        });
        ctx.closePath();
        ctx.fillStyle = fill;
        ctx.fill();
        ctx.strokeStyle = stroke;
        ctx.lineWidth = strokeWidth;
        ctx.stroke();
    }

    function tick(now) {
        if (!running) {
            return;
        }
        if (!startTime) {
            startTime = now;
        }
        render(now - startTime);
        raf = window.requestAnimationFrame(tick);
    }

    function startLoop() {
        if (reduced || running) {
            return;
        }
        running = true;
        startTime = 0;
        raf = window.requestAnimationFrame(tick);
    }

    function stopLoop() {
        running = false;
        if (raf) {
            window.cancelAnimationFrame(raf);
            raf = 0;
        }
    }

    scene._updateMood = function (mood) {
        if (!mood) {
            return;
        }
        if (mood.shape) {
            data.shape = mood.shape;
        }
        if (mood.mood) {
            data.mood = mood.mood;
        }
        if (mood.speed !== undefined && mood.speed !== null) {
            data.speed = Math.max(6, Math.min(45, parseFloat(mood.speed) || data.speed));
        }
        if (mood.lineWeight !== undefined && mood.lineWeight !== null) {
            data.line = Math.max(1.2, Math.min(3.2, parseFloat(mood.lineWeight) || data.line));
        }
        if (mood.fillMode) {
            data.fill = mood.fillMode;
        }
        if (mood.aux) {
            data.aux = String(mood.aux).split(",").map(function (item) {
                return item.trim();
            }).filter(function (item) {
                return item.length > 0;
            });
        }
        if (mood.accentCount !== undefined && mood.accentCount !== null) {
            var accent = parseInt(mood.accentCount, 10);
            if (!isNaN(accent)) {
                data.accent = accent;
            }
        }
        if (mood.intensity !== undefined && mood.intensity !== null) {
            data.intensity = Math.max(0.2, Math.min(0.95, parseFloat(mood.intensity) || data.intensity));
        }
        shape = shapes[data.shape] || shapes.cube;
        scene.setAttribute("data-mood", data.mood);
        scene.setAttribute("data-shape", data.shape);
        scene.setAttribute("data-speed", String(data.speed));
        scene.setAttribute("data-line", String(data.line));
        scene.setAttribute("data-fill", data.fill);
        scene.setAttribute("data-aux", data.aux.join(","));
        scene.setAttribute("data-accent", String(data.accent));
        scene.setAttribute("data-intensity", String(data.intensity));
        startTime = 0;
        if (reduced) {
            render(0);
        } else if (!running) {
            startLoop();
        }
    };

    scene.classList.add("mood-ready");
    resize();
    if (typeof window.ResizeObserver === "function") {
        new window.ResizeObserver(resize).observe(scene);
    } else {
        window.addEventListener("resize", resize);
    }
    document.addEventListener("visibilitychange", function () {
        if (document.hidden) {
            stopLoop();
        } else if (!reduced) {
            startLoop();
        }
    });
    if (reduced) {
        render(0);
    } else {
        startLoop();
    }
}

function moodDot(a, b) {
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
}

function moodSub(a, b) {
    return [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
}

function moodCross(a, b) {
    return [
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0]
    ];
}

function moodNormalize(v) {
    var length = Math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
    if (length < 0.000001) {
        return [0, 0, 0];
    }
    return [v[0] / length, v[1] / length, v[2] / length];
}

function moodNormal(points) {
    return moodNormalize(moodCross(moodSub(points[1], points[0]), moodSub(points[2], points[0])));
}

function rotateMoodPoint(point, rx, ry, rz) {
    var x = point[0];
    var y = point[1];
    var z = point[2];
    var cosX = Math.cos(rx);
    var sinX = Math.sin(rx);
    var y1 = y * cosX - z * sinX;
    var z1 = y * sinX + z * cosX;
    var cosY = Math.cos(ry);
    var sinY = Math.sin(ry);
    var x2 = x * cosY + z1 * sinY;
    var z2 = -x * sinY + z1 * cosY;
    var cosZ = Math.cos(rz);
    var sinZ = Math.sin(rz);
    return [
        x2 * cosZ - y1 * sinZ,
        x2 * sinZ + y1 * cosZ,
        z2
    ];
}

function projectMoodPoint(point, cx, cy, scale) {
    var camera = 4.4;
    var factor = camera / (camera - point[2]);
    return [
        cx + point[0] * scale * factor,
        cy - point[1] * scale * factor
    ];
}

function finalizeMoodShape(vertices, rawFaces) {
    var maxRadius = 0;
    vertices.forEach(function (vertex) {
        maxRadius = Math.max(maxRadius, Math.sqrt(vertex[0] * vertex[0] + vertex[1] * vertex[1] + vertex[2] * vertex[2]));
    });
    if (maxRadius < 0.000001) {
        maxRadius = 1;
    }
    var vs = vertices.map(function (vertex) {
        return [vertex[0] / maxRadius, vertex[1] / maxRadius, vertex[2] / maxRadius];
    });
    var faces = rawFaces.map(function (rawFace) {
        var face = rawFace.slice();
        var center = [0, 0, 0];
        face.forEach(function (index) {
            center[0] += vs[index][0];
            center[1] += vs[index][1];
            center[2] += vs[index][2];
        });
        center = [center[0] / face.length, center[1] / face.length, center[2] / face.length];
        var normal = moodNormal(face.map(function (index) {
            return vs[index];
        }));
        if (moodDot(normal, center) < 0) {
            face.reverse();
            normal = [-normal[0], -normal[1], -normal[2]];
        }
        return {indices: face, normal: normal};
    });
    var edgeMap = {};
    var edges = [];
    faces.forEach(function (face) {
        for (var i = 0; i < face.indices.length; i++) {
            var a = face.indices[i];
            var b = face.indices[(i + 1) % face.indices.length];
            var key = Math.min(a, b) + ":" + Math.max(a, b);
            if (!edgeMap[key]) {
                edgeMap[key] = true;
                edges.push([Math.min(a, b), Math.max(a, b)]);
            }
        }
    });
    return {vertices: vs, faces: faces, edges: edges};
}

function buildMoodIcosahedron() {
    var phi = (1 + Math.sqrt(5)) / 2;
    var vertices = [
        [0, 1, phi], [0, -1, phi], [0, 1, -phi], [0, -1, -phi],
        [1, phi, 0], [-1, phi, 0], [1, -phi, 0], [-1, -phi, 0],
        [phi, 0, 1], [phi, 0, -1], [-phi, 0, 1], [-phi, 0, -1]
    ];
    function isEdge(a, b) {
        var dx = a[0] - b[0];
        var dy = a[1] - b[1];
        var dz = a[2] - b[2];
        return Math.abs(dx * dx + dy * dy + dz * dz - 4) < 0.01;
    }
    var faces = [];
    for (var i = 0; i < vertices.length; i++) {
        for (var j = i + 1; j < vertices.length; j++) {
            if (!isEdge(vertices[i], vertices[j])) {
                continue;
            }
            for (var k = j + 1; k < vertices.length; k++) {
                if (isEdge(vertices[i], vertices[k]) && isEdge(vertices[j], vertices[k])) {
                    faces.push([i, j, k]);
                }
            }
        }
    }
    return finalizeMoodShape(vertices, faces);
}

function buildMoodDodecahedron(ico) {
    var vertices = ico.faces.map(function (face) {
        var sum = [0, 0, 0];
        face.indices.forEach(function (index) {
            sum[0] += ico.vertices[index][0];
            sum[1] += ico.vertices[index][1];
            sum[2] += ico.vertices[index][2];
        });
        return moodNormalize(sum);
    });
    var faces = [];
    for (var vi = 0; vi < ico.vertices.length; vi++) {
        var axis = ico.vertices[vi];
        var faceIds = [];
        ico.faces.forEach(function (face, index) {
            if (face.indices.indexOf(vi) >= 0) {
                faceIds.push(index);
            }
        });
        var reference = Math.abs(axis[0]) < 0.8 ? [1, 0, 0] : [0, 1, 0];
        var u = moodNormalize(moodCross(axis, reference));
        var w = moodNormalize(moodCross(axis, u));
        faceIds.sort(function (a, b) {
            var angleA = Math.atan2(moodDot(vertices[a], w), moodDot(vertices[a], u));
            var angleB = Math.atan2(moodDot(vertices[b], w), moodDot(vertices[b], u));
            return angleA - angleB;
        });
        faces.push(faceIds);
    }
    return finalizeMoodShape(vertices, faces);
}

function createMoodShapes() {
    var ico = buildMoodIcosahedron();
    var cube = finalizeMoodShape([
        [-1, -1, -1], [1, -1, -1], [1, 1, -1], [-1, 1, -1],
        [-1, -1, 1], [1, -1, 1], [1, 1, 1], [-1, 1, 1]
    ], [
        [0, 1, 2, 3], [4, 5, 6, 7], [0, 4, 5, 1],
        [3, 2, 6, 7], [0, 3, 7, 4], [1, 5, 6, 2]
    ]);
    var octahedron = finalizeMoodShape([
        [1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]
    ], [
        [0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4],
        [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]
    ]);
    var tetrahedron = finalizeMoodShape([
        [1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1]
    ], [
        [0, 1, 2], [0, 3, 1], [0, 2, 3], [1, 3, 2]
    ]);
    return {
        cube: cube,
        octahedron: octahedron,
        tetrahedron: tetrahedron,
        icosahedron: ico,
        dodecahedron: buildMoodDodecahedron(ico)
    };
}

function layoutBackgroundDanmaku() {
    var layer = document.getElementById("bgDanmaku");
    if (!layer) {
        return;
    }
    var items = Array.prototype.slice.call(layer.querySelectorAll(".bg-danmaku-item"));
    if (!items.length) {
        return;
    }
    var footer = document.querySelector(".site-footer");
    var documentHeight = Math.max(document.documentElement.scrollHeight, window.innerHeight);
    var footerTop = footer ? footer.getBoundingClientRect().top + window.scrollY : documentHeight;
    var layerHeight = Math.max(320, footerTop - 40);
    layer.style.height = layerHeight + "px";
    var viewportWidth = document.documentElement.clientWidth || window.innerWidth;
    var layerWidth = Math.min(layer.clientWidth || viewportWidth, viewportWidth);
    var reduced = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    var total = items.length;
    items.forEach(function (item, index) {
        var fontSize = 15 + Math.floor(Math.random() * 29);
        item.style.fontSize = fontSize + "px";
        item.style.fontWeight = ["500", "600", "700", "800"][Math.floor(Math.random() * 4)];
        item.style.setProperty("--bg-opacity", (0.05 + Math.random() * 0.07).toFixed(2));
        var itemWidth = Math.max(item.offsetWidth, item.scrollWidth, 60);
        itemWidth = Math.min(itemWidth, layerWidth - 20);
        var band = layerHeight / total;
        var top = (index + 0.5) * band + (Math.random() - 0.5) * band * 0.55;
        top = Math.max(10, Math.min(layerHeight - 50, top));
        item.style.left = "0px";
        item.style.top = Math.round(top) + "px";
        if (reduced) {
            var staticLeft = 10 + Math.random() * Math.max(20, layerWidth - itemWidth - 20);
            item.style.left = Math.round(staticLeft) + "px";
            return;
        }
        var duration = 28 + Math.random() * 24;
        var maxStart = Math.max(10, layerWidth - itemWidth - 10);
        var startX = 10 + Math.random() * Math.max(0, maxStart - 10);
        var progress = (layerWidth - startX) / (layerWidth + itemWidth * 1.2);
        item.style.setProperty("--bg-duration", duration.toFixed(1) + "s");
        item.style.setProperty("--bg-delay", (-progress * duration).toFixed(1) + "s");
    });
}

function renderBackgroundDanmaku(messages) {
    var layer = document.getElementById("bgDanmaku");
    if (!layer) {
        return;
    }
    var fragment = document.createDocumentFragment();
    messages.forEach(function (message) {
        var span = document.createElement("span");
        span.className = "bg-danmaku-item";
        span.title = (message.nickname || "") + " · " + (message.content || "");
        span.textContent = message.content || "";
        fragment.appendChild(span);
    });
    layer.innerHTML = "";
    layer.appendChild(fragment);
    layoutBackgroundDanmaku();
}

function initBackgroundDanmaku() {
    var layer = document.getElementById("bgDanmaku");
    if (!layer) {
        return;
    }
    layoutBackgroundDanmaku();
    if (!window.__bgDanmakuResizeBound) {
        window.__bgDanmakuResizeBound = true;
        var resizeTimer = 0;
        window.addEventListener("resize", function () {
            window.clearTimeout(resizeTimer);
            resizeTimer = window.setTimeout(layoutBackgroundDanmaku, 200);
        });
    }
}

function messageSignature(messages) {
    return messages.map(function (message) {
        return (message.nickname || "") + " · " + (message.content || "");
    }).join("||");
}

function domMessageSignature(layer) {
    return Array.prototype.map.call(layer.querySelectorAll(".bg-danmaku-item"), function (item) {
        return item.getAttribute("title") || item.textContent || "";
    }).join("||");
}

function moodSignature(mood) {
    if (!mood) {
        return "";
    }
    return [
        mood.mood,
        mood.shape,
        mood.speed,
        mood.lineWeight,
        mood.fillMode,
        mood.aux,
        mood.accentCount,
        mood.intensity,
        mood.label
    ].join("|");
}

function sceneMoodSignature() {
    var scene = document.getElementById("moodScene");
    if (!scene) {
        return "";
    }
    var labelElement = document.querySelector(".stage-label.bottom");
    var label = labelElement ? labelElement.textContent.replace("今日情绪 · ", "").trim() : "";
    return [
        scene.getAttribute("data-mood"),
        scene.getAttribute("data-shape"),
        scene.getAttribute("data-speed"),
        scene.getAttribute("data-line"),
        scene.getAttribute("data-fill"),
        scene.getAttribute("data-aux"),
        scene.getAttribute("data-accent"),
        scene.getAttribute("data-intensity"),
        label
    ].join("|");
}

function updateMoodDisplay(mood) {
    var scene = document.getElementById("moodScene");
    if (scene && scene._updateMood) {
        scene._updateMood(mood);
    }
    var labelElement = document.querySelector(".stage-label.bottom");
    if (labelElement && mood.label) {
        labelElement.textContent = "今日情绪 · " + mood.label;
    }
    var indexElement = document.querySelector(".stage-label.top");
    var indexMap = {calm: "01", thinking: "02", lively: "03", warm: "04", quiet: "05"};
    if (indexElement && indexMap[mood.mood]) {
        indexElement.textContent = "MOOD / " + indexMap[mood.mood];
    }
}

function initLiveMessages() {
    var layer = document.getElementById("bgDanmaku");
    if (!layer || !window.fetch) {
        return;
    }
    var apiUrl = new URL("api/home/messages", document.baseURI).href;
    var lastMessageSignature = domMessageSignature(layer);
    var lastMoodSignature = sceneMoodSignature();
    var syncing = false;

    function poll() {
        if (document.hidden || syncing) {
            return;
        }
        syncing = true;
        window.fetch(apiUrl, {cache: "no-store"})
            .then(function (response) {
                if (!response.ok) {
                    throw new Error("request failed");
                }
                return response.json();
            })
            .then(function (data) {
                if (!data || !Array.isArray(data.messages)) {
                    return;
                }
                var nextMessageSignature = messageSignature(data.messages);
                if (nextMessageSignature !== lastMessageSignature) {
                    renderBackgroundDanmaku(data.messages);
                    lastMessageSignature = nextMessageSignature;
                }
                if (data.mood) {
                    var nextMoodSignature = moodSignature(data.mood);
                    if (nextMoodSignature !== lastMoodSignature) {
                        updateMoodDisplay(data.mood);
                        lastMoodSignature = nextMoodSignature;
                    }
                }
            })
            .catch(function () {
            })
            .then(function () {
                syncing = false;
            });
    }

    poll();
    window.setInterval(poll, 2500);
    document.addEventListener("visibilitychange", function () {
        if (!document.hidden) {
            poll();
        }
    });
    window.addEventListener("storage", function (event) {
        if (event.key === "cocktailsa-message-version") {
            poll();
        }
    });
}
