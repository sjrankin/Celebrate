import simd

extension SceneLayout {
    /// Rolling grassland under a very wide sky, with far mountains.
    static func plain() -> SceneLayout {
        var scene = SceneLayout(atmosphere: Atmosphere(
            skyTop: [0.008, 0.012, 0.06], skyHorizon: [0.3, 0.2, 0.28],
            moonDirection: [-0.5, 0.3, -0.81], ambient: [0.25, 0.24, 0.34]
        ), seed: 8)
        scene.ground([0.14, 0.15, 0.06])
        for index in -5...5 {
            let x = Float(index) * 34 + scene.random.float(-9...9)
            let height = scene.random.float(6...12)
            scene.add(.cone, at: [x, -1, scene.random.float(-122 ... -108)],
                      size: [height * 5.5, height, height * 3], color: [0.06, 0.05, 0.13])
        }
        let grasses: [SIMD3<Float>] = [[0.3, 0.27, 0.09], [0.18, 0.22, 0.07], [0.38, 0.3, 0.12]]
        for index in 0..<900 {
            let x = scene.random.float(-55...55)
            let z = scene.random.float(-35...34)
            let height = scene.random.float(0.5...1.5)
            scene.add(.cone, at: [x, 0, z], size: [0.3, height, 0.3],
                      color: grasses[index % grasses.count],
                      lean: scene.random.float(-0.3...0.3))
        }
        // One lone tree.
        scene.leafyTree(at: [-22, 0, -10], height: 12, colors: [[0.1, 0.2, 0.07]])
        // Rocks come in threes, as every reader of the funny pages knows.
        let rocks: [SIMD3<Float>] = [[-31, 3, 1.3], [-11, -3, 1], [4, 9, 1.1], [24, -8, 1.4],
                                     [31, 6, 0.9]]
        for spot in rocks {
            scene.threeRocks(at: [spot.x, 0, spot.y], size: spot.z)
        }
        // Big game, well apart from the rocks.
        let herds: [(species: Animal.Species, homes: [SIMD2<Float>])] = [
            (.giraffe, [[14, -24], [-3, -27]]),
            (.lion, [[-21, 14], [-9, 16]]),
            (.tiger, [[18, 15], [5, 20]]),
            (.gazelle, [[-22, -22], [9, -14], [-32, -14], [36, -18]]),
        ]
        for herd in herds {
            for home in herd.homes {
                scene.animals.append(Animal(
                    species: herd.species, home: [home.x, 0, home.y], size: 0.9
                ))
            }
        }
        scene.lantern(at: [14, 1, 4], color: [1.0, 0.6, 0.25])
        return scene
    }

    /// Three smooth domes side by side, the middle one the biggest.
    private mutating func threeRocks(at base: SIMD3<Float>, size: Float) {
        let stone: SIMD3<Float> = [0.34, 0.33, 0.36]
        let rocks: [(offset: Float, width: Float, height: Float)] = [
            (-2.2, 2.1, 1.2), (0, 2.7, 1.8), (2.1, 1.8, 0.95),
        ]
        for rock in rocks {
            // Sunk to the middle, so that only the dome shows.
            add(.sphere, at: base + [rock.offset * size, 0, 0],
                size: [rock.width, rock.height * 2, rock.width * 0.8] * size, color: stone)
        }
    }
}
